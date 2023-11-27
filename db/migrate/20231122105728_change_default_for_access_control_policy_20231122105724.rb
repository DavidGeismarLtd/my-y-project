class ChangeDefaultForAccessControlPolicy20231122105724 < ActiveRecord::Migration[7.0]
  def change
            # default_acl = YAML.load_file('config/acl_template.yml').with_indifferent_access
            # model = 'registration_request'.to_sym
      
            # change_column_default :users, :access_control_list, default_acl
      
            # Manager.find_each do |manager|
            #   acl = if manager.access_control_list.is_a?(Hash)
            #     manager.access_control_list.with_indifferent_access
            #   else
            #     JSON.parse(manager.access_control_list).with_indifferent_access
            #   end
            #   acl[model] = acl[model].nil? ? default_acl[model] : acl[model].merge(default_acl[model])
            #   manager.update!(access_control_list: acl)
            # end
  end
end
