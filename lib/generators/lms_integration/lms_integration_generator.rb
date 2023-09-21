# rails generate lms_integration NAME_OF_LMS RESOURCE1 RESOURCE2 ...
# canvas resources :

# - courses
# - enrollments
# - group
# - module
# should add a flag for the resources -> learning_item
# if the resource is a learning_item
# 
class LmsIntegrationGenerator < Rails::Generators::NamedBase
  argument :resources, type: :array, default: [], banner: "resource resource"
  source_root File.expand_path(__dir__)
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
    add_new_lms_namespace
    create_auth_migration(skip_sso)
    modify_global_config_model(skip_sso)
    modify_global_config_dashboard(skip_sso)
    modify_account_model
    create_lms_module_file
    create_resource_models
    unless skip_sso
      create_single_sign_on_service_file
      add_single_specific_single_sign_on_to_generic_router
    end
    # add_registration_to_lms_types
    # need to add the flag --learning-item to the resources
    # def remove_user_from_learning_item
    #   case learning_item_type
    #   when 'ThreeSixtyLearning::Group'
    #     remove_user_from_three_sixty_learning_group
    #   when 'ThreeSixtyLearning::Session'
    #     remove_user_from_three_sixty_learning_session
    #   when 'RiseUp::Training'
    #     remove_user_from_rise_up_training
    #   when 'RiseUp::Group'
    #     remove_user_from_rise_up_group
    #   when 'RiseUp::SessionGroup'
    #     remove_user_from_rise_up_session_group
    #   end
    # end
    create_lms_services_files
  end

  private

  def add_new_lms_namespace
    t  insert_into_file 'app/lib/lms_type.rb', after: /def self.namespace_for(lms_type)\?\s*case lms_type\n/ do
      <<-RUBY
      when '#{name}'
        "LearningManagementSystems::#{name.camelize}}"
      RUBY
    end
  end

  def create_resource_models
    resources.each do |resource|
      create_model(resource)
    end
  end

  def create_model(resource)
    singular_resource = resource.singularize
    create_model_concern_files(resource)
    run "rails g model #{name}/#{singular_resource} lms_id:string lms_data:jsonb account:references --skip-collision-check"
    # model should not belong to account but include Tenantable
    # if it's a learning item it should  include LearningItemSupport
    # if it has the flag session it should include SessionSupport
    # if it has the flag sessionable it should include SessionableSupport
    migration_name = Dir.glob("db/migrate/*_create_#{name}_#{singular_resource.pluralize}.rb").last

    inject_into_file migration_name, after: "t.timestamps\n    end\n" do
      "    add_index :#{name}_#{singular_resource.pluralize}, [:lms_id, :account_id], unique: true\n"
    end
    # model_path = "app/models/#{name}/#{resource.singularize}.rb"
    # inject_into_file model_path, after: "class #{resource.camelize}\n" do
    #   "include Tenantable"
    # end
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
  
      insert_into_file model_path, encrypted_lines, after: "# secrets\n"
    else
      puts "Couldn't locate the global_config.rb model. Please make sure it exists and rerun the generator."
    end
  end
  
  
  def create_single_sign_on_service_file
    template_path = File.expand_path("../templates/single_sign_on_service.rb", __FILE__)
    target_path = "app/services/single_sign_on/#{name}/build_redirect_url_service.rb"
    @lms_name = name
    template template_path, target_path
  end

  def add_single_specific_single_sign_on_to_generic_router
    generic_single_sign_on_path = "app/services/single_sign_on_service/build_redirect_url_service.rb"
    insert_into_file generic_single_sign_on_path, after: "case account.lms_type\n" do
      "when #{name}
        SingleSignOn::#{name.camelize}::BuildRedirectUrlService.call(user:, learning_item:)"
    end
    

  end

  def create_model_concern_files(resource)
    singular_resource = resource.singularize
    # what does File.expand_path do ?
    template_path = File.expand_path("../templates/model_concern.rb", __FILE__)
    target_path = "app/models/concerns/lms/#{name}/#{singular_resource}.rb"
    @lms_name = name
    @resource = singular_resource
    template template_path, target_path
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
    end
  end

  def create_service_file(lms_service)
    template_path = File.expand_path("../templates/#{lms_service}.rb", __FILE__)
    target_path = "app/services/learning_management_systems/#{name}/#{lms_service}.rb"
    @lms_name = name
    @resources = resources
    template template_path, target_path
  end

  def modify_account_model
    account_model_path = "app/models/account.rb"
    
    # Ensure that the file exists before we attempt to modify it.
    if File.exist?(account_model_path)
      # Create the new enum entry
      new_enum_entry = "#{name}: '#{name}', "
  
      # Find the enum definition and insert the new entry
      # add new entry to enum
      add_new_lms_type_to_account

      # add to lms_credenials
      add_to_account_model_generic_lms_credentials_present

      # Insert the new credentials_present? method
      add_to_account_model_specific_lms_credentials_present
      # gsub_file account_model_path, /enum lms_type: \{"\\0#{new_enum_entry}"
    else
      puts "Couldn't locate the account.rb model. Please make sure it exists and rerun the generator."
    end
  end

  def add_new_lms_type_to_account
    # add new entry to enum
    gsub_file account_model_path, /enum lms_type: \{(.*)\}/ do |match|
      match.gsub(/enum lms_type: \{(.*)\}/, "enum lms_type: {#{new_enum_entry}\\1}")
    end
  end
 
  def add_to_account_new_sso_active
    insert_into_file 'app/models/account.rb', after: /def sso_active\?\s*case lms_type\n/ do
      <<-RUBY
      when '#{name}'
        "global_config.#{name}_sso_secret.present? && global_config.#{name}_base_url.present?"
      RUBY
    end
  end

  def add_to_account_model_generic_lms_credentials_present
    insert_into_file 'app/models/account.rb', after: /def lms_credentials_present\?\s*case lms_type\n/ do
      <<-RUBY
      when '#{name}'
        #{name}_credentials_present?
      RUBY
    end
  end

  def add_to_account_model_specific_lms_credentials_present
    insert_into_file 'app/models/account.rb', after: "def lms_credentials_present?\n    ...\n  end\n" do
      <<-RUBY

      def #{name}_credentials_present?
        global_config.#{name}_public_api_key.present? && global_config.#{name}_private_api_key.present?
      end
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
    insert_into_file dashboard_path, after: "ATTRIBUTE_TYPES = {\n" do
      "    " + attributes.join(",\n    ") + ",\n"
    end
    
    # Insert into FORM_ATTRIBUTES
    insert_into_file dashboard_path, after: " FORM_ATTRIBUTES = %i[\n" do
      "    #{name}_public_api_key\n    #{name}_private_api_key\n" + (skip_sso ? "" : "    #{name}_sso_secret\n")
    end
  end
end
