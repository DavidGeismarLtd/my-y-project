class AddLmsDataToUser < ActiveRecord::Migration[6.1]
  def change
    add_column :users, :lms_data, :jsonb, null: false, default: '{}'
  end
end
