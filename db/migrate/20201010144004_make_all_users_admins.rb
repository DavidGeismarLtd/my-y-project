class MakeAllUsersAdmins < ActiveRecord::Migration[6.0]
  def change
    User.update_all(admin: true)
  end
end
