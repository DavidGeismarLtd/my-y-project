# frozen_string_literal: true

module LearningManagementSystems
  module RiseUp
    class SyncService < ApplicationService
      include Rails.application.routes.url_helpers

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
          create_product_from_ru_object(ru_object) if ["rise_up/training"].include?(resource_name)
        end

        def create_product_from_ru_object(ru_object)
          base_attributes = {
            account: account,
            learning_item: ru_object,
            publication_status: build_publication_status(ru_object),
            acquisition_mode: "no_payment",
          }

          existing_product = ::Product.find_by(
            learning_item_id: ru_object.id, 
            learning_item_type: ru_object.class.to_s, 
            account_id: account.id
          )
          unless existing_product
            Product.create(
              base_attributes.merge(product_translatable_attributes(ru_object)))
          end
        end

        def build_publication_status(ru_object)
           # Get the translated product attributes (assumed to be built already)
          product_attrs = product_translatable_attributes(ru_object)

          # The list of locales available on the account
          available_locales = ru_object.account.available_languages_codes

          available_locales.each_with_object({}) do |locale, status|
            # Try to fetch each required attribute.
            # We use fallbacks:
            #   - For headline, fall back to the yunoo_title if a specific headline isn’t available.
            #   - For short_description, fall back to goals.
            headline        = product_attrs["headline_#{locale}"]
            yunoo_title     = product_attrs["yunoo_title_#{locale}"]
            short_desc      = product_attrs["short_description_#{locale}"]
            description     = product_attrs["description_#{locale}"]
            
            # All required fields must be present (non-nil and not blank)
            published = [headline, yunoo_title, short_desc, description].all? { |v| v.present? }
            status[locale] = published
          end
        end

        # Returns a hash of translatable attributes (title, description, etc.)
      # for all available languages on the account, including the main language.
        def product_translatable_attributes(ru_object)
          lms_data = ru_object.lms_data
          lms_translations = lms_data["translations"]
          rise_up_main_language = lms_data["language"]


           # Start by building translations for the main Rise Up language
          # only if it's supported by the account's available languages
          main_language_translations = if account.has_language?(rise_up_main_language)
            account_main_language = account.default_language_code
            description_text = Nokogiri::HTML(lms_data["description"])&.text
            prerequisites_text = Nokogiri::HTML(lms_data["prerequisites"])&.text
            goals_text = Nokogiri::HTML(lms_data["objective"])&.text
            {
              "yunoo_title_#{account_main_language}" => lms_data["title"],
              "headline_#{account_main_language}" => description_text&.truncate(100),
              "short_description_#{account_main_language}" => description_text&.truncate(200),
              "description_#{account_main_language}" => description_text,
              "prerequisites_#{account_main_language}" => prerequisites_text,
              "goals_#{account_main_language}" => goals_text
            }
          else
            {}
          end
          
          # For all other available languages, check if a translation exists
          # in the LMS data (exact match or via fallback like "fr" => "fr-FR")
          other_translations = account.available_languages_codes.each_with_object({}) do |language_code, hash|
            translation = find_translation_by_language(lms_translations, language_code)

            next unless translation

            description_text = Nokogiri::HTML(translation["description"])&.text
            prerequisites_text = Nokogiri::HTML(translation["prerequisite"])&.text
            goals_text = Nokogiri::HTML(translation["objective"])&.text

            hash["yunoo_title_#{language_code}"] = translation["title"]
            hash["description_#{language_code}"] = description_text
            hash["headline_#{language_code}"] = description_text&.truncate(100)
            hash["short_description_#{language_code}"] = description_text&.truncate(200)
            hash["prerequisites_#{language_code}"] = prerequisites_text
            hash["goals_#{language_code}"] = goals_text
          end
          # Merge main language translations with the rest and return
          main_language_translations.merge(other_translations)
        end

        # Finds the translation for a language code, either exact or fallback
        def find_translation_by_language(translations, language_code)
          translations.find { |t| t["language"] == language_code } ||
            translations.find { |t| t["language"].start_with?("#{language_code}-") }
        end
      end
    end
  end
end
