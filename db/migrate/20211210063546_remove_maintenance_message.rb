class RemoveMaintenanceMessage < ActiveRecord::Migration[6.1]
  def change
    # GlobalConfig.find_each do |gc|
    #   maintenance_page = Page.find_by(name: 'maintenance', account: gc.account)
    #   description_field = EditableField.find_by(
    #     page: maintenance_page,
    #     label: 'description'
    #   )
    #   description_field.value = gc.maintenance_message
    #   description_field.save!
    # end
    remove_column :global_configs, :maintenance_message, :text
  end
end
