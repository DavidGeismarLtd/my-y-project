module LearningManagementSystems
  module CanvasInstructure
    class SyncService < ApplicationService
      attr_accessor :account

      REMOTE_RESOURCES = %w[
        canvas_instructure/course
      ].freeze

      def initialize(account:)
        self.account = account
      end

      def call
        REMOTE_RESOURCES.each do |resource|
          puts "----------------------------------synchronizing \#{resource}-------------------------------------------------------"
          Synchronizer.new(account, resource).synchronize!
          puts "----------------------------------finished sync \#{resource}-------------------------------------------------------"
        end
        account.update(lms_sync_status: 'completed', last_lms_sync_date: Time.now)
      end

      class Synchronizer
        attr_accessor :account, :resource_name, :items, :lms_client

        def initialize(account, resource_name)
          # model is the account
          self.account = account
          self.lms_client = account.lms_client
          self.resource_name = resource_name
        end

        def synchronize!
          absent_from_lms_scope.update_all(lifecycle: 'archived')
          all_remote_data.map(
            &method(:upsert_resource)
          )
        end

        def all_remote_data
          return items if items

          self.items = lms_client.send(retrieve_from_canvas_instructure_method)
          items
        end

        def plural_resource_name
          @plural_resource_name ||= resource_name.tr('/', '_').pluralize
        end

        def retrieve_from_canvas_instructure_method
          "retrieve_active_#{plural_resource_name}".gsub('_canvas_instructure', '')
        end

        def absent_from_lms_scope
          account.send(
            plural_resource_name
          ).where.not(
            lms_id: remote_data_ids
          )
        end

        def remote_data_ids
          all_remote_data.map(&:id)
        end

        def pluralized_resource
          resource_name.gsub('canvas_instructure/', '').pluralize
        end

        def upsert_resource(lms_resource)
          resource_name
            .classify
            .constantize
            .upsert_from_canvas_instructure(
              lms_resource,
              account
            )
        end
      end
    end
  end
end
