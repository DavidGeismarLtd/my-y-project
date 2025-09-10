class UniqueEmailForNonCollaborators < ActiveRecord::Migration[7.2]
  disable_ddl_transaction! # safer on big tables

  def up
    # If it exists, drop the old index. If it’s already gone, this won’t error.
    remove_index :users, name: "index_users_on_email_and_account_id", if_exists: true

    # Add the new partial, case-insensitive unique index (only if not already present).
    add_index :users,
              "lower(email), account_id",
              unique: true,
              where: "type <> 'Collaborator' AND email IS NOT NULL AND email <> ''",
              name: "uniq_non_collab_email_per_account",
              algorithm: :concurrently,
              if_not_exists: true
  end

  def down
    remove_index :users, name: "uniq_non_collab_email_per_account", if_exists: true
    add_index :users, [:email, :account_id],
              unique: true,
              name: "index_users_on_email_and_account_id",
              algorithm: :concurrently,
              if_not_exists: true
  end
end
