class AddLmsIdToCustomFields < ActiveRecord::Migration[6.1]
  def change
    add_column :custom_fields, :lms_id, :string
    add_index :custom_fields, [:lms_id, :account_id], unique: true
  end
end
