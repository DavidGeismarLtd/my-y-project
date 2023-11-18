require 'rails/generators'
require 'yaml'
#  how to use
# rails g acl_update organization_credit/new/create/index/show
# module Generators
  module AclUpdate
    class AclUpdateGenerator < Rails::Generators::NamedBase
      desc "This generator modifies the ACL template to add a new model/action access"

      def update_acl_template
        # Get the model and actions from the generator argument
        model, *actions = name.split('/')
        # Load the existing ACL template
        acl = YAML.load_file('config/acl_template.yml')
        # Update the template
        acl[model] ||= {}
        actions.each { |action| acl[model][action] = true }
        # Save the updated template back to the file
        File.open('config/acl_template.yml', 'w') { |f| f.write(acl.to_yaml) }
      end

      def generate_migration
        @timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
        generate("migration", "change_default_for_access_control_policy_#{@timestamp}")
      end

      def update_users
        # Update all users to include the new access and change default access_control_list
        model, *actions = name.split('/')
        inject_into_file Dir.glob("db/migrate/*_change_default_for_access_control_policy_#{@timestamp}.rb").last, after: "def change\n" do
          <<-RUBY
            default_acl = YAML.load_file('config/acl_template.yml').with_indifferent_access
            model = '#{model}'.to_sym
      
            change_column_default :users, :access_control_list, default_acl
      
            Manager.find_each do |manager|
              acl = if manager.access_control_list.is_a?(Hash)
                manager.access_control_list.with_indifferent_access
              else
                JSON.parse(manager.access_control_list).with_indifferent_access
              end
              acl[model] = acl[model].nil? ? default_acl[model] : acl[model].merge(default_acl[model])
              manager.update!(access_control_list: acl)
            end
          RUBY
        end
      end
    end
  end
# end