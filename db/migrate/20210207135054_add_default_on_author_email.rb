class AddDefaultOnAuthorEmail < ActiveRecord::Migration[6.0]
  def up
    Author.where(email: nil).update_all(email: 'pedagogie@zedental.com')
    change_column_default :authors, :email, 'pedagogie@zedental.com'
  end

  def down
    change_column_default :authors, :email, false
  end
end
