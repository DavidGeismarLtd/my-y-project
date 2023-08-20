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

# ex rails generate model_policy_dashboard ForcedrevocationLink product:references organization:references expiration_datetime:datetime required_revocation_count:integer --skip-model --skip-policy --skip-dashboard
module Generators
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
          generate_factory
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
        generate 'model', "#{name} product:references organization:references expiration_datetime:datetime required_revocation_count:integer"
        rake 'db:migrate'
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
end