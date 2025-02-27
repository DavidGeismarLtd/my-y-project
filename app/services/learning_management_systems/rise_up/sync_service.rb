# frozen_string_literal: true

module LearningManagementSystems
  module RiseUp
    # import/sync methods for groups
    class SyncService < ApplicationService
      include Rails.application.routes.url_helpers
      attr_accessor :account

      # add new resource Partner from riseup api
      # https://api.riseup.ai/documentation/#api-Partners-GetPartners
      # to associate Training with partners
      # I should use the attribute scopes “scopes”: [
      #       {
      #         “partner”: 38092
      #     },
      #     {
      #         “internal”: true
      #     }
      # ],-> scopes https://api.riseup.ai/documentation/#api-Courses-GetCourses
      # to associate TrainingPath with partners 
      # https://api.riseup.ai/documentation/#api-LearningPaths-GetLearningPaths
      # idpartner

      # chez partner 
      # color
      # img -> copy from ru
      # name -> name copy from riseup
      # description

      # 
      REMOTE_RESOURCES = %w[
        category
        skill
        rise_up/training
        rise_up/training_path
        rise_up/module
        rise_up/group
        rise_up/session
        rise_up/session_group
        rise_up/custom_header
      ].freeze

      def initialize(account:)
        self.account = account
      end

      def call
        last_lms_sync_date = Time.now
        REMOTE_RESOURCES.each do |resource|
          next if resource == 'rise_up/custom_header' && account.riseup_custom_headers_status_no_custom_header?
          next if resource == 'rise_up/session' && account.rise_up_session_groups_enabled
          next if resource == 'rise_up/session_group' && !account.rise_up_session_groups_enabled

          puts "----------------------------------syncrhonizing #{resource}-------------------------------------------------------"
          # begin
          RiseUpSynchronizer.new(account, resource).synchronize!
          # rescue ::RiseUp::ApiResponseError => e
          #   if e.message == "Unauthorized - Training sessions are disabled try to access classroom sessions endpoint instead"
          #     next
          #   else
          #     raise e
          #   end
          # end
          puts "----------------------------------finished sync #{resource}-------------------------------------------------------"
        end
        account.update(last_lms_sync_date:, lms_sync_status: 'completed')
        # ActionView::Template::Error: undefined method `find_script_name' for nil:NilClass (ActionView::Template::Error)
        # broadcast_successful_sync
      end

      def broadcast_successful_sync
        Turbo::StreamsChannel.broadcast_replace_to(
          "account_#{account.id}",
          target: "lms_sync_status_#{account.id}",
          partial: 'admin/syncs/lms_sync_status',
          locals: { account: }
        )
      end

      class RiseUpSynchronizer
        def initialize(account, resource_name)
          # model is the account
          self.account = account
          self.lms_client = account.lms_client
          self.resource_name = resource_name
        end

        # syncWithMarketplace-> false I dont sync but if the key does not exist I sync
        # true as string
        def synchronize!
          # puts '----------------------------------destroying removed resources from LMS locally-------------------------------------------------------'
          absent_from_lms_scope.update_all(lifecycle: 'archived')
          case resource_name
          when 'rise_up/module'
            all_remote_data.map(
              &method(:upsert_resource)
            )
          when 'rise_up/custom_header'
            all_remote = all_remote_data
            parents = all_remote.select { |item| item.parent_id.present? }
            parents.each do |parent|
              upsert_resource(parent)
            end
            children = all_remote - parents
            children.each do |child|
              upsert_resource(child)
            end
          else # puts '----------------------------------finished destroying removed resources from LMS locally-------------------------------------------------------'
            updated_since_last_sync_remote_data.map(
              &method(:upsert_resource)
            )
            created_since_last_sync_remote_data.map(
              &method(:upsert_resource)
            )
          end
        end

        def updated_since_last_sync_remote_data
          return updated_since_last_sync_items if updated_since_last_sync_items

          self.updated_since_last_sync_items = lms_client.send(
            retrieve_from_rise_up_method,
            updated_since_last_sync_params
          )
          updated_since_last_sync_items
        end

        def created_since_last_sync_remote_data
          return created_since_last_sync_items if created_since_last_sync_items

          self.created_since_last_sync_items = lms_client.send(
            retrieve_from_rise_up_method,
            created_since_last_sync_params
          )
          created_since_last_sync_items
        end

        def updated_since_last_sync_params
          base_params = base_request_params
          if account.global_config.rise_up_partner_id.present?
            base_params.merge!({ idpartner: account.global_config.rise_up_partner_id })
          end
          formatted_last_sync_date = account.last_lms_sync_date&.strftime('%Y-%m-%d %H:%M:%S')
          if account.last_lms_sync_date
            base_params.merge!({
                                 'modificationdate[gte]' => formatted_last_sync_date
                               })
          end
          base_params
        end

        # for session and sessions group maybe only where endDate >= day.today
        # /sessions?startdate[gt]=2022-01-01
        def created_since_last_sync_params
          base_params = base_request_params
          # if account.global_config.rise_up_partner_id.present?
          #   base_params.merge!({ idpartner: account.global_config.rise_up_partner_id })
          # end
          formatted_last_sync_date = account.last_lms_sync_date&.strftime('%Y-%m-%d %H:%M:%S')
          if account.last_lms_sync_date
            base_params.merge!({
                                 'creationdate[gte]' => formatted_last_sync_date
                               })
          end
          base_params
        end

        def retrieve_from_rise_up_method
          "retrieve_all_pages_#{plural_rise_up_resource}".gsub('_rise_up', '')
        end

        def plural_rise_up_resource
          if resource_name == 'category'
            'training_categories'
          else
            plural_resource_name
          end
        end

        def base_request_params
          resource_name == 'rise_up/training' ? { state: 'validated' } : {}
        end

        def upsert_resource(lms_resource)
          resource_name
            .classify
            .constantize
            .upsert_from_rise_up(
              lms_resource,
              account
            )
        end

        def all_remote_data
          return items if items

          begin
            self.items = lms_client.send(retrieve_from_rise_up_method)
            items
          rescue ::RiseUp::ApiResponseError => e
            unless e.message == 'Unauthorized - Training sessions are disabled try to access classroom sessions endpoint instead'
              raise e
            end

            account.update(
              rise_up_session_groups_enabled: false,
              rise_up_session_mode: 'session'
            )
          end
        end

        def remote_data_ids
          all_remote_data.map(&:id)
        end

        def absent_from_lms_scope
          account.send(
            plural_resource_name
          ).where.not(
            lms_id: remote_data_ids
          )
        end

        #  curl https://reqbin.com/echo
        # -H "Cache-Control: must-revalidate"
        # -H "Pragma: no-cache"
        # -H "Expires: 0"
        # curl "https://api.riseup.ai/v3/modules?creationdate[gte]=2023-03-26 10:43:01" -H "Content-Type: application/json"  -H "Authorization: Bearer 9f5e3f4989c7fd2e29f7badbd38eed0da6c3ccf9"

        def resource_sym
          @resource_sym ||= plural_resource_name.to_sym
        end

        # TODO: Associations should also be prefixed by three_sixty_learning
        # example : has_many :three_sixty_learning_courses
        def plural_resource_name
          @plural_resource_name ||= resource_name.tr('/', '_').pluralize
        end

        attr_accessor :account, :resource_name, :items, :lms_client, :updated_since_last_sync_items,
                      :created_since_last_sync_items
      end
    end
  end
end
