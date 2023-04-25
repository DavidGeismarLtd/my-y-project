class AddLmsDataToRegistrations < ActiveRecord::Migration[7.0]
  def change
    add_column :registrations, :lms_data, :jsonb, null: false, default: '{}'
    add_column :registrations, :lms_id, :string
    add_index :registrations, [:account_id, :lms_id], unique: true, where: 'lms_id IS NOT NULL'
  end
end
