class ChangeDefaultForAccessControlPolicy20231031081708 < ActiveRecord::Migration[7.0]
  def change
    default_acl = YAML.load_file('config/acl_template.yml').with_indifferent_access
    change_column_default :users, :access_control_list, default_acl
  end
end
