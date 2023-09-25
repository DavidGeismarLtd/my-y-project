class RenameNameLmsName < ActiveRecord::Migration[7.0]
  def change
    remove_index :three_sixty_learning_custom_fields, name: "index_three_sixty_learning_custom_fields_on_name_and_account_id"
    rename_column :three_sixty_learning_custom_fields, :name, :lms_name
    add_index :three_sixty_learning_custom_fields, [:lms_name, :account_id], unique: true, name: "index_three_sixty_learning_custom_fields_on_name_and_account_id"
  end
end
