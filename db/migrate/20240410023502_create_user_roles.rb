class CreateUserRoles < ActiveRecord::Migration[7.0]
  def change
    create_table :user_roles do |t|
      t.references :user, null: false, foreign_key: true
      t.references :role, null: false, foreign_key: true

      t.timestamps
    end

    # Ensuring a user cannot have the same role multiple times
    add_index :user_roles, [:user_id, :role_id], unique: true
  end
end
