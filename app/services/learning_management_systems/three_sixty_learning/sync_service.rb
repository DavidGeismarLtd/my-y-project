# frozen_string_literal: true

module LearningManagementSystems
  module ThreeSixtyLearning
    # import/sync methods for groups
    class SyncService < ApplicationService
      attr_accessor :account

      REMOTE_RESOURCES = %w[
        three_sixty_learning/course
        three_sixty_learning/group
        three_sixty_learning/program
        three_sixty_learning/session
        three_sixty_learning/custom_field
        three_sixty_learning/paths
        three_sixty_learning/path_sessions
      ].freeze
      # FIXME, you should have only one limit error and have the class as data
      class ExceededProcessableRemoteSkillsLimit < StandardError; end

      class ExceededProcessableRemoteSessionsLimit < StandardError; end

      class ExceededProcessableRemoteProgramsLimit < StandardError; end

      class ExceededProcessableRemoteGroupsLimit < StandardError; end

      class ExceededProcessableRemoteCoursesLimit < StandardError; end

      def initialize(account:)
        self.account = account
      end

      def call
        REMOTE_RESOURCES.each do |resource|
          puts "----------------------------------syncrhonizing #{resource}-------------------------------------------------------"
          Synchronizer.new(account, resource).synchronize!
          puts "----------------------------------finished sync #{resource}-------------------------------------------------------"
        end
      end

      class Synchronizer
        def initialize(account, resource_name)
          # model is the account
          self.account = account
          self.lms_client = account.lms_client
          self.resource_name = resource_name
        end

        def synchronize!
          puts '----------------------------------destroying removed resources from LMS locally-------------------------------------------------------'
          absent_from_lms_scope.update_all(lifecycle: 'archived')
          puts '----------------------------------finished destroying removed resources from LMS locally-------------------------------------------------------'
          remote_data.each do |lms_resource|
            puts "----------------------------------creating/updating #{lms_resource}-------------------------------------------------------"
            upsert_resource(lms_resource)
          end
        end

        def upsert_resource(lms_resource)
          # this still needs to run in sync
          # in the future we should parrallelize
          # we should have a different queue for each resource
          # Priorities :
          # 1 courses groups custom_fields
          # 2 programs paths
          # 3 sessions path_sessions
          ::ThreeSixtyLearning::UpsertResourceJob.perform_now(
            resource_name,
            lms_resource.class.to_s,
            lms_resource.to_json,
            account.id
          )
        end

        def remote_data
          return items if items

          self.items = lms_client.send("retrieve_#{plural_resource_name}".gsub('_three_sixty_learning', ''))

          items
        end

        def remote_data_ids
          attr_id = plural_resource_name == 'three_sixty_learning_path_sessions' ? :sessionId : :_id
          remote_data.map do |element|
            element.send(attr_id)
          end
        end

        def absent_from_lms_scope
          account.send(
            plural_resource_name
          ).where.not(
            lms_id: remote_data_ids
          )
        end

        protected

        def resource_sym
          @resource_sym ||= plural_resource_name.to_sym
        end

        # TODO: Associations should also be prefixed by three_sixty_learning
        # example : has_many :three_sixty_learning_courses
        def plural_resource_name
          @plural_resource_name ||= resource_name.tr('/', '_').pluralize
        end

        attr_accessor :account, :resource_name, :items, :lms_client
      end
    end
  end
end
