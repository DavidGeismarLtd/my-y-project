# frozen_string_literal: true

module LearningManagementSystems
  module RiseUp
    # import/sync methods for groups
    class SyncService < ApplicationService
      attr_accessor :account

      REMOTE_RESOURCES = %w[
        rise_up/training
        rise_up/module
        rise_up/group
        rise_up/session
        rise_up/training_path
      ].freeze

      def initialize(account:)
        self.account = account
      end

      def call
        REMOTE_RESOURCES.each do |resource|
          puts "----------------------------------syncrhonizing #{resource}-------------------------------------------------------"
          RiseUpSynchronizer.new(account, resource).synchronize!
          puts "----------------------------------finished sync #{resource}-------------------------------------------------------"
        end
      end

      class RiseUpSynchronizer
        def initialize(account, resource_name)
          # model is the account
          self.account = account
          self.lms_client = account.lms_client
          self.resource_name = resource_name
        end

        def synchronize!
          # puts '----------------------------------destroying removed resources from LMS locally-------------------------------------------------------'
          # absent_from_lms_scope.destroy_all
          # puts '----------------------------------finished destroying removed resources from LMS locally-------------------------------------------------------'
          remote_data.each do |lms_resource|
            Mobility.with_locale account.default_locale do
              create_or_update_resource(lms_resource)
            end
          end
        rescue ::RiseUp::ExpiredTokenError => e
          account.global_config.update(rise_up_access_token_details: nil)
          ClientService.call(global_config: account.global_config)
          syncrhonize!
        end

        def create_or_update_resource(lms_resource)
          resource_name
            .classify
            .constantize
            .create_or_update_from_rise_up(
              lms_resource,
              account.id
            )
        end

        def remote_data
          return items if items

          self.items = lms_client.send("retrieve_#{plural_resource_name}".gsub!('_rise_up', ''))
          items
        end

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
