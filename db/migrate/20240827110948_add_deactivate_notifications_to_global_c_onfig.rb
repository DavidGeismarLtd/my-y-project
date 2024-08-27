class AddDeactivateNotificationsToGlobalCOnfig < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :email_notifications_activated, :boolean, default: false
  end
end
