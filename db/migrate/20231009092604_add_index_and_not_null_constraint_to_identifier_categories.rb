class AddIndexAndNotNullConstraintToIdentifierCategories < ActiveRecord::Migration[7.0]
  def change
    add_column :categories, :identifier, :string
    # add unique index identifier account
    add_index :categories, [:identifier, :account_id], unique: true
    # identifier can't be null
    change_column_null :skills, :identifier, false
  end
end
