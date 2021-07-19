class ReindexUsersByEmailAndSubdomain < ActiveRecord::Migration[6.0]
  # db/migrate/XXX_reindex_users_by_email_and_subdomain.rb
  def up
    remove_index :users, :email
    add_index :users, [:email, :account_id], :unique => true
  end

  def down
    remove_index :users, [:email, :account_id]
    add_index :users, :email, :unique => true
  end
end
