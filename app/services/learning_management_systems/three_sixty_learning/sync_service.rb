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

      def initialize(account:)
        self.account = account
      end

      def call
        last_lms_sync_date = Time.now
        REMOTE_RESOURCES.each do |resource|
          puts "----------------------------------syncrhonizing #{resource}-------------------------------------------------------"
          ResourceSynchronizer.new(account, resource).synchronize!
          puts "----------------------------------finished sync #{resource}-------------------------------------------------------"
        end
        account.update(lms_sync_status: 'completed', last_lms_sync_date:)
      end

      class ResourceSynchronizer
        def initialize(account, resource_name)
          # model is the account
          self.account = account
          self.lms_client = account.lms_client
          self.resource_name = resource_name
        end

        def synchronize!
          puts '----------------------------------destroying removed resources from LMS locally-------------------------------------------------------'
          archive_resources
          puts '----------------------------------finished destroying removed resources from LMS locally-------------------------------------------------------'
          upsert_resources
        end

        private

        def archive_resources
          ::LearningManagementSystems::ThreeSixtyLearning::ArchiveResourcesService.call(account:,
                                                                                        plural_resource_name:, remote_data:)
        end

        def upsert_resources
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
          @remote_data ||= lms_client.send("retrieve_#{plural_resource_name}".gsub('_three_sixty_learning', ''))
        end

        # TODO: Associations should also be prefixed by three_sixty_learning
        # example : has_many :three_sixty_learning_courses
        def plural_resource_name
          @plural_resource_name ||= resource_name.tr('/', '_').pluralize
        end

        attr_accessor :account, :resource_name, :lms_client
      end
    end
  end
end
