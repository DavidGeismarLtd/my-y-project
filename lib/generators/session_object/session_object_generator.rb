# module Generators
# rails generate learning_item:learning_item Course --lms_name=canvas_instructure

module SessionObject
  class SessionObjectGenerator < Rails::Generators::NamedBase
    source_root File.expand_path('templates', __dir__)
    class_option :lms_name, type: :string, desc: "Name of the LMS"
    class_option :belongs_to, type: :string, desc: "The parent model the course item belongs to"

    def generate_files
      @lms_name = options[:lms_name]
      generate_model
      generate_products_session_object_model
      generate_factory
      generate_model_spec
      generate_migration
      generate_concern
      generate_dashboard
      generate_specific_fetch_available_sessions_service
      generate_view
      update_product_dashboard
      generate_policy
      update_learnable_concern
      include_association_on_account_model
      include_new_association_into_product_model
      update_registration_model
    end

    private

    def generate_factory
      template "factory.rb", "spec/factories/#{@lms_name}/#{name.underscore}.rb"
    end

    def generate_specific_fetch_available_sessions_service
      template "fetch_available_sessions_for_product.rb", "app/services/learning_management_systems/#{@lms_name}/fetch_available_sessions_for_product.rb"
    end
    

    def generate_view
      template "view.html.erb", "app/views/#{@lms_name.underscore}/#{name.underscore.pluralize}/_#{name.underscore}.html.erb"
    end

    def add_to_product_model_new_learning_item
      file = "app/models/product.rb"
      insert_into_file file, before: "# INSERT_NEW_LMS_LEARNING_ITEM_CLASS" do
        <<-RUBY
          when '#{@lms_name.classify}::#{name.classify}'
            learning_item.to_global_id.to_s
        RUBY
      end
    end

    def generate_model_spec
      template "model_spec.rb", "spec/models/#{@lms_name}/#{name.underscore}_spec.rb"
    end
    
    def generate_model
      template "model.rb", "app/models/#{@lms_name}/#{name.underscore}.rb"
    end

    def generate_products_session_object_model
      template "products_session_object_model.rb", "app/models/#{@lms_name}/products_#{name}.rb"
    end 

    def generate_migration
      migration_name = "create_#{@lms_name.underscore}_#{name.underscore.pluralize}"
      template "migration.rb", "db/migrate/#{Time.now.utc.strftime('%Y%m%d%H%M%S')}_#{migration_name}.rb"
    end

    def generate_concern
      template "concern.rb", "app/models/concerns/lms/#{@lms_name}/#{name.underscore}.rb"
    end

    def generate_dashboard
      template "dashboard.rb", "app/dashboards/#{@lms_name}/#{name.underscore}_dashboard.rb"
    end

    def generate_policy
      template "policy.rb", "app/policies/#{@lms_name}/#{name.underscore}_policy.rb"
      base_policy_path = Rails.root.join("app/policies/#{@lms_name}/base_policy.rb")
      template "base_policy.rb", base_policy_path unless File.exist?(base_policy_path)
    end

    def generate_specific_data_mapping_service
      template "data_mapping_service.rb", "app/services/learning_management_systems/#{@lms_name}/data_mappings/#{name.underscore}_service.rb"
    end

    def generate_specific_data_mapping_service_spec
      template "data_mapping_service_spec.rb", "spec/services/learning_management_systems/#{@lms_name}/data_mappings/#{name.underscore}_service_spec.rb"
    end

    def update_data_mappings_service
      service_path = "app/services/learning_management_systems/data_mappings_service.rb"
      new_case_line = <<-RUBY
        when '#{@lms_name.classify}::#{name.classify}'
          ::LearningManagementSystems::#{@lms_name.classify}::DataMappings::#{name.classify}Service.call(learning_item: learning_item)
      RUBY
      insert_into_file service_path, before: "# INSERT_NEW_LMS_DATA_MAPPING_SERVICE" do
        "#{new_case_line}\n"
      end
    end

    def update_product_dashboard
      dashboard_path = "app/dashboards/product_dashboard.rb"
      new_class_line = <<-RUBY
        #{@lms_name}_#{name.underscore.pluralize}: Field::HasMany.with_options(
          export: false,
          class_name: '#{ @lms_name.classify }::#{ name.classify }', 
          display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_#{ @lms_name }? }
        ),
      RUBY
    
      # Insert the new class line before the closing bracket of the classes array
      insert_into_file dashboard_path, before: "# INSERT_NEW_LMS_SESSION_OBJECT" do
        "#{new_class_line}"
      end
    end

    def update_learnable_concern
      insert_into_file "app/models/concerns/learnable.rb", before: "# INSERT_NEW_LMS_ASSOCIATION" do
        <<-RUBY
        has_one :#{@lms_name.underscore}_#{name.underscore}, through: :self_ref, source: :learning_item, source_type: #{@lms_name.classify}::#{name.classify}.name
        RUBY
      end
    end
    

    def generate_specific_product_repository
      template "product_repository.rb", "app/repositories/#{@lms_name}/product_repository.rb"
    end

    def update_generic_product_repository
      # Insert the new LMS type for the `organization_products_published_in_current_locale` scope
      insert_into_file "app/repositories/product_repository.rb", before: "# INSERT_ADDITIONAL_LMS_CASE_FOR_organization_products_published_in_current_locale" do
        <<-RUBY
        when '#{ @lms_name }'
          ::Product.#{ @lms_name.underscore }_organization_products_published_in_current_locale
        RUBY
      end

      # Insert the new LMS type for the `product_credit_count` scope
      insert_into_file "app/repositories/product_repository.rb", before: "# INSERT_ADDITIONAL_LMS_CASE_FOR_product_credit_count" do
        <<-RUBY
        when '#{ @lms_name }'
          #{ @lms_name.underscore }_product_credit_count(organization)
        RUBY
      end
    end
    
    
    def update_registration_model
      insert_into_file "app/models/registration.rb", before: "# INSERT_ADDITIONAL_LMS_CASE_FOR_remove_user_from_learning_item" do
        <<-RUBY
        when '#{ @lms_name.classify }::#{ name.classify }'
          remove_user_from_#{ @lms_name.underscore }_#{ name.underscore }
        RUBY
      end

      insert_into_file "app/models/registration.rb", before: "# INSERT_ADDITIONAL_LMS_CASE_FOR_add_user_to_learning_item" do
        <<-RUBY
        when '#{ @lms_name.classify }::#{ name.classify }'
          add_user_to_#{ @lms_name.underscore }_#{ name.underscore }
        RUBY
      end

      insert_into_file "app/models/registration.rb", before: "# INSERT_NEW_METHOD_remove_user_from_learning_item_method" do
        <<-RUBY
        def remove_user_from_#{ @lms_name.underscore }_#{ name.underscore }
          # Logic to remove user from #{ @lms_name.classify }::#{ name.classify }
        end
        RUBY
      end

      insert_into_file "app/models/registration.rb", before: "# INSERT_NEW_METHOD_add_user_to_learning_item_method" do
        <<-RUBY
        def add_user_to_#{ @lms_name.underscore }_#{ name.underscore }
          # Logic to add user to #{ @lms_name.classify }::#{ name.classify }
        end
        RUBY
      end
    end

    def include_association_on_account_model
      insert_into_file "app/models/account.rb", before: "# INSERT_NEW_LMS_MODEL" do
        <<-RUBY
        has_many :#{@lms_name.underscore}_#{name.underscore.pluralize}, class_name: #{@lms_name.classify}::#{name.classify}.name,
        dependent: :destroy
        RUBY
      end
    end

    def include_new_association_into_product_model
      insert_into_file "app/models/product.rb", before: "# INSERT_NEW_LMS_SESSION_OBJECT_ASSOCIATION" do
        <<-RUBY
          has_many :#{ @lms_name }_products_#{ name }s, dependent: :destroy,
          class_name: '#{ @lms_name.classify }::Products#{ name.classify }'
          has_many :#{ @lms_name }_#{ name }s, through: :#{ @lms_name }_products_#{ name }s, source: '#{ name.underscore }',
          source: '#{ name.underscore }', class_name: '#{ @lms_name.classify }::#{ name.classify }'
        RUBY
      end
    end  
  end
# end
end