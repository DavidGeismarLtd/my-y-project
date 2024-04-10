class CreateUserRoles < ActiveRecord::Migration[7.0]
  def change
    create_table :user_roles do |t|
      t.references :user, null: false, foreign_key: true
      t.references :role, null: false, foreign_key: true

      t.timestamps
    end

    # Ensuring a user cannot have the same role multiple times
    add_index :user_roles, [:user_id, :role_id], unique: true
    User.find_each do |user|
      role = Role.find_by(name: user.type)
      if role
        UserRole.create!(user: user, role: role)
      else
        puts "Role not found for user #{user.id} with type #{user.type}"
      end
    end
  end
end
