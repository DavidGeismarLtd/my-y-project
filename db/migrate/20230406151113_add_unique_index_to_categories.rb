class AddUniqueIndexToCategories < ActiveRecord::Migration[7.0]
  def change
    add_index :categories, [:account_id, :lms_id], unique: true, where: 'lms_id IS NOT NULL'
  end
end
