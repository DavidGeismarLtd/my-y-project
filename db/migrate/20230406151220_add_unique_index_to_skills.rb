class AddUniqueIndexToSkills < ActiveRecord::Migration[7.0]
  def change
    remove_index :skills, column: [:lms_id, :account_id], unique: true
    add_index :skills, [:lms_id, :account_id], unique: true, where: 'lms_id IS NOT NULL'
  end
end
