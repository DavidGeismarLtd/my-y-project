# frozen_string_literal: true

module LearningManagementSystems
  module RiseUp
    class SyncService < ApplicationService
      include Rails.application.routes.url_helpers

      REMOTE_RESOURCES = %w[
        category
        skill
        rise_up/partner
        rise_up/training
        rise_up/training_path
        rise_up/module
        rise_up/group
        rise_up/session
        rise_up/session_group
        rise_up/custom_header
      ].freeze

      attr_reader :account

      def initialize(account:)
        @account = account
      end

      def call
        last_sync_date = Time.now

        REMOTE_RESOURCES.each do |resource|
          next if skip_resource?(resource)

          Rails.logger.info "Synchronizing resource: #{resource}"
          synchronize_resource(resource)
          Rails.logger.info "Finished synchronizing resource: #{resource}"
        end

        account.update(last_lms_sync_date: last_sync_date, lms_sync_status: 'completed')
        broadcast_successful_sync
      end

      private

      # Extract resource skipping logic for clarity.
      def skip_resource?(resource)
        return true if resource == 'rise_up/custom_header' && account.riseup_custom_headers_status_no_custom_header?
        return true if resource == 'rise_up/session' && account.rise_up_session_groups_enabled
        return true if resource == 'rise_up/session_group' && !account.rise_up_session_groups_enabled

        false
      end
      
      def ru_synchronizer
        account.name == "riseupcontent" ? RiseUpContentSynchronizer : RiseUpSynchronizer
      end

      # Wraps the resource sync logic, handling any errors specific to the resource.
      def synchronize_resource(resource)
        synchronizer = ru_synchronizer.new(account, resource)
        begin
          synchronizer.synchronize!
        rescue ::RiseUp::ApiResponseError => e
          handle_api_error(e, resource)
        end
      end

      def handle_api_error(error, resource)
        if error.message == "Unauthorized - Training sessions are disabled try to access classroom sessions endpoint instead"
          Rails.logger.warn "Skipping #{resource}: #{error.message}"
        else
          raise error
        end
      end

      def broadcast_successful_sync
        return if ENV['SEEDING'] == 'true'

        Turbo::StreamsChannel.broadcast_replace_to(
          "account_#{account.id}",
          target: "lms_sync_status_#{account.id}",
          partial: 'admin/syncs/lms_sync_status',
          locals: { account: account }
        )
      end

      # ----------------------------
      # Inner Synchronizer Class
      # ----------------------------
      class RiseUpSynchronizer
        attr_reader :account, :resource_name, :lms_client

        def initialize(account, resource_name)
          @account = account
          @resource_name = resource_name
          @lms_client = account.lms_client
        end

        def synchronize!
          archive_absent_resources

          case resource_name
          when 'rise_up/module'
            process_all_remote_data { |item| upsert_resource(item) }
          when 'rise_up/custom_header'
            process_custom_headers
          else
            process_updated_and_created_resources
          end
        end

        def process_updated_and_created_resources
          (updated_since_last_sync_remote_data + created_since_last_sync_remote_data).each do |item|
            upsert_resource(item)
          end
        end

        def process_custom_headers
          all_remote = all_remote_data
          parents  = all_remote.select { |item| item.parent_id.present? }
          children = all_remote - parents

          (parents + children).each { |item| upsert_resource(item) }
        end

        def process_all_remote_data
          all_remote_data.each { |item| yield(item) }
        end

        def updated_since_last_sync_remote_data
          @updated_since_last_sync_items ||= lms_client.send(
            retrieve_from_rise_up_method,
            updated_since_last_sync_params
          )
        end

        def created_since_last_sync_remote_data
          @created_since_last_sync_items ||= lms_client.send(
            retrieve_from_rise_up_method,
            created_since_last_sync_params
          )
        end

        def updated_since_last_sync_params
          params = base_request_params.dup
          params.merge!(idpartner: account.global_config.rise_up_partner_id) if account.global_config.rise_up_partner_id.present?
          params['modificationdate[gte]'] = account.last_lms_sync_date.strftime('%Y-%m-%d %H:%M:%S') if account.last_lms_sync_date
          params
        end

        def created_since_last_sync_params
          params = base_request_params.dup
          params['creationdate[gte]'] = account.last_lms_sync_date.strftime('%Y-%m-%d %H:%M:%S') if account.last_lms_sync_date
          params
        end

        def retrieve_from_rise_up_method
          "retrieve_all_pages_#{plural_rise_up_resource}".gsub('_rise_up', '')
        end

        def plural_rise_up_resource
          resource_name == 'category' ? 'training_categories' : plural_resource_name
        end

        def plural_resource_name
          @plural_resource_name ||= resource_name.tr('/', '_').pluralize
        end

        def base_request_params
          resource_name == 'rise_up/training' ? { state: 'validated' } : {}
        end

        def upsert_resource(lms_resource)
          resource_name.classify.constantize.upsert_from_rise_up(lms_resource, account)
        end

        def all_remote_data
          @items ||= lms_client.send(retrieve_from_rise_up_method)
        rescue ::RiseUp::ApiResponseError => e
          if e.message == 'Unauthorized - Training sessions are disabled try to access classroom sessions endpoint instead'
            account.update(rise_up_session_groups_enabled: false, rise_up_session_mode: 'session')
            []
          else
            raise e
          end
        end

        def remote_data_ids
          all_remote_data.map(&:id)
        end

        def archive_absent_resources
          account.send(plural_resource_name).where.not(lms_id: remote_data_ids).update_all(lifecycle: 'archived')
        end
      end

      class RiseUpContentSynchronizer < RiseUpSynchronizer
        include TranslationHelper
       
        def upsert_resource(lms_resource)
          # Extract the syncWithMarketplace attribute.
          # This handles both hash-like objects and objects that might respond to a method.
          # 
          sync_value = if lms_resource.respond_to?(:[])
                         lms_resource["syncWithMarketplace"]
                       elsif lms_resource.respond_to?(:syncWithMarketplace)
                         lms_resource.syncWithMarketplace
                       end
        
          # If syncWithMarketplace is explicitly set to "false", skip this resource.
          if sync_value == "false"
            Rails.logger.info "Skipping resource #{lms_resource.respond_to?(:id) ? lms_resource.id : 'unknown'} because syncWithMarketplace is false"
            return
          end
          # Otherwise, sync the resource.
          ru_object = resource_name.classify.constantize.upsert_from_rise_up(lms_resource, account)
          upsert_product_from_ru_object(ru_object) if resource_name == "rise_up/training"

        end

        def upsert_product_from_ru_object(ru_object)
          now = Time.current
        
          # build the full set of attributes, including timestamps
          attrs = {
            learning_item_id:   ru_object.id,
            learning_item_type: ru_object.class.to_s,
            account_id:         account.id,
            publication_status: PublicationStatusBuilder.new(ru_object, account).build,
            acquisition_mode:   "no_payment",
            created_at:         now,
            updated_at:         now
          }.merge(
            ProductAttributesBuilder.new(ru_object, account).build
          )
        
          # single INSERT … ON CONFLICT DO UPDATE, with our manual timestamps
          Product.upsert(
            attrs,
            unique_by: %i[learning_item_id learning_item_type account_id]
          )
        
          # reload the AR object so we can run your association logic
          product = Product.find_by(
            learning_item: ru_object,
            account:       account
          )
        
          # post‑upsert hooks
          associate_product_to_entity(   product, ru_object) if linked_entities(ru_object)
          associate_product_to_skills(   product, ru_object)
          associate_product_to_categories(product, ru_object)
        
          product
        end

        def associate_product_to_entity(product, ru_object)
          return unless ru_object.lms_data['scopes'].present?
          # Associate the product with the entity linked to the Rise Up partner.
          linked_entities(ru_object)
            .find_each do |entity|
              # Check if the product is already associated with the entity
              # to avoid duplicates
              next if EntitiesProduct.exists?(product: product, entity: entity)
              # Create the association
              assoc = EntitiesProduct.new(
                product: product,
                entity: entity,
                account: account
              ) 

              unless assoc.save
                Rails.logger.warn("EntitiesProduct failed to save: #{assoc.errors.full_messages}")
              end
          end
        end

        def associate_product_to_skills(product, ru_object)
          skills_ids = ru_object.lms_data['skills']
          return unless skills_ids.present? && skills_ids.any?
        
          skills_ids.each do |skill_id|
            skill = Skill.find_by(lms_id: skill_id)
            unless skill
              Rails.logger.warn("No Skill found with lms_id: #{skill_id}")
              next
            end
            next if product.skills.exists?(id: skill.id)
            ProductsSkill.create(product: product, skill: skill)
          end
        end

        def associate_product_to_categories(product, ru_object)
          categories_ids = ru_object.lms_data['categories']
          return unless categories_ids.present? && categories_ids.any?
        
          categories_ids.each do |cat_id|
            category = Category.find_by(lms_id: cat_id)
            unless category
              Rails.logger.warn("No Category found with lms_id: #{cat_id}")
              next
            end
            next if product.categories.exists?(id: category.id)
            CategoriesProduct.create(product: product, category: category, account: account)
          end
        end

        def linked_entities(ru_object)
          scopes = ru_object.lms_data['scopes']
  
          # Filter out only scopes with a 'partner' key and extract the partner id values.
          partner_ids = scopes.select { |scope| scope.key?('partner') }
                              .map { |scope| scope['partner'] }
          Entity.joins(:rise_up_partner).where(rise_up_partners: { lms_id: partner_ids })
        end
      end
    end
  end
end
