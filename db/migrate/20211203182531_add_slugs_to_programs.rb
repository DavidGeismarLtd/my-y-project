class AddSlugsToPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs, :slug, :string
    add_index :programs, [:slug, :account_id], unique: true
  end
end
