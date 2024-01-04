class ChangeDefaultForAccessControlPolicy20240104073301 < ActiveRecord::Migration[7.0]
  def change
    default_acl = YAML.load_file('config/acl_template.yml').with_indifferent_access
    change_column_default :users, :access_control_list, default_acl

    Manager.find_each do |manager|
      acl = if manager.access_control_list.is_a?(Hash)
        manager.access_control_list.with_indifferent_access
      else
        JSON.parse(manager.access_control_list).with_indifferent_access
      end
      acl['yunoo/path'.to_sym] = acl['yunoo/path'.to_sym].nil? ? default_acl['yunoo/path'.to_sym] : acl['yunoo/path'.to_sym].merge(default_acl['yunoo/path'.to_sym])
      acl['yunoo/course'.to_sym] = acl['yunoo/course'.to_sym].nil? ? default_acl['yunoo/course'.to_sym] : acl['yunoo/course'.to_sym].merge(default_acl['yunoo/course'.to_sym])
      manager.update(access_control_list: acl)
    end
  end
end
