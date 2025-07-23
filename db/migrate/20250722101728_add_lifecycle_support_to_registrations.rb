class AddLifecycleSupportToRegistrations < ActiveRecord::Migration[7.2]
  def change
    # Set default lifecycle for existing records
    add_column :registrations, :lifecycle, :string, default: 'live' 
    Registration.update_all(lifecycle: 'live')
    # forbid null values in lifecycle column
    change_column_null :registrations, :lifecycle, false
  end
end
