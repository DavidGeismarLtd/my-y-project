class AddAuthenticationOptionsToCatalogs < ActiveRecord::Migration[7.0]
  def change
    add_column :catalogs, :allow_user_signin, :boolean, default: true, null: false
    add_column :catalogs, :allow_user_signup, :boolean, default: true, null: false
  end
end
