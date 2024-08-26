# rails generate lms_integration NAME_OF_LMS RESOURCE1 RESOURCE2 ...
# canvas resources :

# - courses
# - enrollments
# - group
# - module
# should add a flag for the resources -> learning_item
# if the resource is a learning_item
# 
# module Generators
module LmsIntegration
  class LmsIntegrationGenerator < Rails::Generators::NamedBase
    source_root File.expand_path('templates', __dir__)
    class_option :with_skill, type: :boolean, default: false, desc: "add skill concern"
    class_option :with_category, type: :boolean, default: false, desc: "add category concern"
    class_option :skip_sso, type: :boolean, default: false, desc: "Skip the creation of single_sign_on files"
    MINIMAL_INTEGRATION_LMS_SERVICE = [
      'find_or_create_user_service', 
      'find_user_service', 
      'create_user_service', 
      'client_service',
      'sync_service'
    ]

    def create_files
      skip_sso = options[:skip_sso]
      with_skill = options[:with_skill]
      with_category = options[:with_category]
      # modify_demo_account_creation_service
      add_new_lms_namespace
      create_auth_migration(skip_sso)
      modify_global_config_model(skip_sso)
      modify_global_config_dashboard(skip_sso)
      modify_account_model
      create_lms_module_file
      unless skip_sso
        create_single_sign_on_service_file
        add_single_specific_single_sign_on_to_generic_router
      end
      if with_skill
        template "skill_concern.rb", "app/models/concerns/lms/#{name}/skill.rb"
        insert_skill_concern_into_skill_model
      end
      if with_category
        template "category_concern.rb", "app/models/concerns/lms/#{name}/category.rb"
        insert_category_concern_into_category_model
      end
      create_lms_services_files
      # add_new_lms_to_individual_learner_find_or_create_user_service
      create_product_seed_service
    end

    private

    def create_product_seed_service
      target_path = "app/services/seed/#{name}/create_products_service.rb"
      template "product_seed_service.rb", target_path
    end

    def insert_skill_concern_into_skill_model
      insert_into_file 'app/models/skill.rb', before: "# INSERT_NEW_LMS_SKILL_CONCERN" do
        "include Lms::#{name.camelize}::Skill\n"
      end
    end

    def add_new_lms_to_individual_learner_find_or_create_user_service
      file = "app/services/individual_learners/find_or_create_user_service.rb"
      insert_into_file file, before: "# INSERT_NEW_LMS_FIND_OR_CREATE_USER_SERVICE" do
        <<-RUBY
        when '#{name}'
          LearningManagementSystems::#{name.camelize}::FindOrCreateUserService.call(user:)
        RUBY
      end
    end

    def insert_category_concern_into_category_model
      insert_into_file 'app/models/category.rb', before: "# INSERT_NEW_LMS_CATEGORY_CONCERN" do
        "include Lms::#{name.camelize}::Category\n"
      end
    end

    def add_new_lms_namespace
      insert_into_file 'app/lib/lms_type.rb', before: "# INSERT_NEW_LMS_TYPE" do
        <<-RUBY
        when '#{name}'
          LearningManagementSystems::#{name.camelize}
        RUBY
      end
    end

    def create_auth_migration(skip_sso)
      timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
      migration_name = "#{timestamp}_add_encrypted_columns_for_#{name}_to_global_configs.rb"
      migration_path = "db/migrate/#{migration_name}"
    
      columns = [
        "add_column :global_configs, :#{name}_public_api_key_ciphertext, :text",
        "add_column :global_configs, :#{name}_private_api_key_ciphertext, :text",
        "add_column :global_configs, :#{name}_base_url, :string"
      ]
    
      # Only add the sso_secret column if skip_sso is false
      columns << "add_column :global_configs, :#{name}_sso_secret_ciphertext, :text" unless skip_sso
    
      create_file migration_path do
        <<-MIGRATION
    class AddEncryptedColumnsFor#{name.camelize}ToGlobalConfigs < ActiveRecord::Migration[6.0]
      def change
        #{columns.join("\n    ")}
      end
    end
        MIGRATION
      end
    end  

    def modify_global_config_model(skip_sso)
      model_path = "app/models/global_config.rb"
    
      # Ensure that the file exists before we attempt to modify it.
      if File.exist?(model_path)
        encrypted_lines = <<-LINES
          has_encrypted :#{name}_public_api_key
          has_encrypted :#{name}_private_api_key
        LINES
    
        # Only add the sso_secret line if skip_sso is false
        unless skip_sso
          encrypted_lines << "  has_encrypted :#{name}_sso_secret\n"
        end
    
        insert_into_file model_path, encrypted_lines, after: "# INSERT_NEW_LMS_SECRETS\n"
      else
        puts "Couldn't locate the global_config.rb model. Please make sure it exists and rerun the generator."
      end
    end
    
    
    def create_single_sign_on_service_file
      target_path = "app/services/single_sign_on/#{name}/build_redirect_url_service.rb"
      template "single_sign_on_service.rb", target_path
    end

    def add_single_specific_single_sign_on_to_generic_router
      generic_single_sign_on_path = "app/services/single_sign_on/build_redirect_url_service.rb"
      insert_into_file generic_single_sign_on_path, before: "# INSERT_NEW_LMS_TYPE" do
        "when #{name}
          SingleSignOn::#{name.camelize}::BuildRedirectUrlService.call(user:, learning_item:)"
      end
    end

    def create_lms_module_file
      create_file "app/models/#{name}.rb" do
        <<-FILE
    module #{name.camelize}
      def self.table_name_prefix
        '#{name}_'
      end
    end
        FILE
      end
    end

    def create_lms_services_files
      MINIMAL_INTEGRATION_LMS_SERVICE.each do |service|
        create_service_file(service)
        create_service_spec_file(service)
      end
    end

    def create_service_spec_file(service)
      target_path = "spec/services/learning_management_systems/#{name}/#{service}_spec.rb"
      template "#{service}_spec.rb", target_path
    end

    def create_service_file(lms_service)
      target_path = "app/services/learning_management_systems/#{name}/#{lms_service}.rb"
      template "#{lms_service}.rb", target_path
    end

    def modify_account_model
      # Ensure that the file exists before we attempt to modify it.
      insert_new_enum_lms_type_to_account
      # add to lms_credenials
      add_to_account_model_generic_lms_credentials_present

      # Insert the new credentials_present? method
      add_to_account_model_specific_lms_credentials_present
    end

    def insert_new_enum_lms_type_to_account
      insert_into_file 'app/models/account.rb', before: "}, _prefix: :lms_type" do
        <<-RUBY
          #{name}: '#{name}',
        RUBY
      end
    end
  
    def add_to_account_new_sso_active
      insert_into_file 'app/models/account.rb', before: "# INSERT_NEW_LMS_SSO_ACTIVE" do
        <<-RUBY
        when '#{name}'
          "global_config.#{name}_sso_secret.present? && global_config.#{name}_base_url.present?"
        RUBY
      end
    end

    def add_to_account_model_generic_lms_credentials_present
      insert_into_file 'app/models/account.rb', before: " # INSERT_NEW_CASE_LMS_CREDENTIALS" do
        <<-RUBY
        when '#{name}'
          #{name}_credentials_present?
        RUBY
      end
    end

    def add_to_account_model_specific_lms_credentials_present
      insert_into_file 'app/models/account.rb', after: "# INSERT_NEW_LMS_CREDENTIALS_METHOD" do
        <<-RUBY

        def #{name}_credentials_present?
          global_config.#{name}_public_api_key.present? && global_config.#{name}_private_api_key.present?
        end
        RUBY
      end
    end
    
    def modify_demo_account_creation_service
      demo_account_path = "app/services/seed/demo_account_creation_service.rb"
      insert_into_file demo_account_path, before: "# INSERT_NEW_LMS_CREDENTIALS" do
        <<-RUBY
          #{name}_public_api_key: ENV.fetch('DEMO_#{name.upcase}_PUBLIC_API_KEY', nil),
          #{name}_private_api_key: ENV.fetch('DEMO_#{name.upcase}_PRIVATE_API_KEY', nil),
          #{name}_base_url: ENV.fetch('DEMO_#{name.upcase}_BASE_URL', nil),
        RUBY
      end
    end

    def modify_global_config_dashboard(skip_sso)
      dashboard_path = "app/dashboards/global_config_dashboard.rb"
      
      # Define attributes to be added
      attributes = [
        "#{name}_public_api_key: Field::Password.with_options(\n      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_#{name}? }\n    )",
        "#{name}_private_api_key: Field::Password.with_options(\n      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_#{name}? }\n    )",
        "#{name}_base_url:  Field::String.with_options(\n      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_#{name}? }\n    )"
      ]
    
      # Add sso_secret attribute if skip_sso is false
      attributes << "#{name}_sso_secret: Field::Password.with_options(\n      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_#{name}? }\n    )" unless skip_sso
    
      # Insert into ATTRIBUTE_TYPES
      insert_into_file dashboard_path, before: "# INSERT_NEW_LMS_CREDENTIALS" do
        "    " + attributes.join(",\n    ") + ",\n"
      end
      
      # Insert into FORM_ATTRIBUTES
      insert_into_file dashboard_path, after: " FORM_ATTRIBUTES = %i[\n" do
        "    #{name}_public_api_key\n    #{name}_private_api_key\n" "#{name}_base_url" + (skip_sso ? "" : "    #{name}_sso_secret\n")
      end
    end
  end
end
# end