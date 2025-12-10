class AddDefaultOnAuthorEmail < ActiveRecord::Migration[6.0]
  def up
    change_column_default :authors, :email, 'pedagogie@yunoo.com'
  end

  def down
    change_column_default :authors, :email, false
  end
end
