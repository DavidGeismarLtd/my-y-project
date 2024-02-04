# ModelPolicyDashboardGenerator
#
# This generator creates a model, associated policy, and dashboard with a single command.
# It also automatically adds a route to the `admin` namespace for the newly created resource.
# You can optionally skip any of these steps.
#
# Usage:
#
#   rails generate model_policy_dashboard MODEL_NAME [field[:type][:index] field[:type][:index]] [options]
#
# Example:
#
#   rails generate model_policy_dashboard User name:string email:string:uniq --skip-policy
#
# This command will generate a User model with a name (string type) and email (string type, with a unique index),
# a dashboard for the User model, and will add a `resources :users` line to the `admin` namespace in your `config/routes/admin.rb` file.
# It will skip the generation of a policy for the User model.
#
# Options:
#
#   [--skip-model]        # Skip model generation
#   [--skip-policy]       # Skip policy generation
#   [--skip-dashboard]    # Skip dashboard generation

# ex rails generate model_policy_dashboard ForcedRevocationLink product:references organization:references expiration_datetime:datetime required_revocation_count:integer --skip-model --skip-policy --skip-dashboard
# module Generators
  module ModelPolicyDashboard
    class ModelPolicyDashboardGenerator < Rails::Generators::NamedBase
      argument :attributes, type: :array, default: [], banner: "field[:type][:index] field[:type][:index]"
      class_option :skip_model, type: :boolean, default: false, desc: "Skip model generation"
      class_option :skip_policy, type: :boolean, default: false, desc: "Skip policy generation"
      class_option :skip_dashboard, type: :boolean, default: false, desc: "Skip dashboard generation"
      class_option :skip_admin_routes, type: :boolean, default: false, desc: "Skip adding route to admin namespace"
      source_root File.expand_path('templates', __dir__)

      def create_assets
        unless options[:skip_model]
          generate_model
          inject_tenantable_in_model
          # generate_factory
        end
        generate_policy unless options[:skip_policy]
        generate_dashboard unless options[:skip_dashboard]
        add_route_to_admin_namespace unless options[:skip_admin_routes]
      end

      private

      def generate_factory
        template 'factory.rb.erb', File.join('spec/factories', class_path, "#{file_name.pluralize}.rb")
      end

      def generate_attribute_value(attribute)
        case attribute.type
        when :string
          'Faker::Lorem.word'
        when :integer
          'Faker::Number.number(digits: 2)'
        when :references
          "association :#{attribute.name}"
        when :datetime
          'Time.now'
        when :date
          'Date.today'
        else
          'nil'
        end
      end

      def generate_model
        model_attributes = attributes.map do |attribute|
          type_with_options = attribute.type.to_s
          # Use the correct method names with ? to check for indexes
          type_with_options += ":index" if attribute.has_index? || attribute.has_uniq_index?
          "#{attribute.name}:#{type_with_options}"
        end.join(' ')
      
        generate 'model', "#{name} #{model_attributes}"
        # Removed the automatic migration call to allow for manual migration
      
        # The line to automatically migrate the database is removed to avoid premature migration
      end

      def generate_policy
        generate 'pundit:policy', name, '--no-test-framework'
      end

      def generate_dashboard
        generate 'administrate:dashboard', name
      end

      def inject_tenantable_in_model
        inject_into_class "app/models/#{name.underscore}.rb", name.camelize do
          "  include Tenantable\n"
        end
      end

      def add_route_to_admin_namespace
        insert_into_file 'config/routes/admin.rb', after: "namespace :admin do\n" do
          "  resources :#{name.underscore.pluralize}\n"
        end
      end
    end
  end
# end

# rails generate model_policy_dashboard DefaultProduct stripe_live_price_id:string stripe_live_product_id:string stripe_test_price_id:string stripe_test_product_id:string account_id:bigint learning_item_id:integer learning_item_type:string stripe_payment_mode:string acquisition_mode:string allow_online_payment:boolean default_price_with_tax_cents:integer default_price_without_tax_cents:integer stripe_product_description:string stripe_product_name:string price_cents_currencies:jsonb price_recurring_interval:string price_tiers:jsonb
