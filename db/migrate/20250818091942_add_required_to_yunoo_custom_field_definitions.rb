class AddRequiredToYunooCustomFieldDefinitions < ActiveRecord::Migration[7.2]
  def change
    add_column :yunoo_custom_field_definitions, :required, :boolean, null: false, default: false
    add_index  :yunoo_custom_field_definitions, :required
  end
end
