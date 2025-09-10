class UniqueEmailForNonCollaborators < ActiveRecord::Migration[7.2]
  disable_ddl_transaction! # safer on big tables

  def up
    # Drop the existing unique index
    remove_index :users, name: "index_users_on_email_and_account_id"

    # Recreate as a partial unique index (case-insensitive, and skip blanks)
    add_index :users,
              "lower(email), account_id",
              unique: true,
              where: "type <> 'Collaborator' AND email IS NOT NULL AND email <> ''",
              name: "uniq_non_collab_email_per_account",
              algorithm: :concurrently
  end

  def down
    remove_index :users, name: "uniq_non_collab_email_per_account"
    add_index :users, [:email, :account_id],
              unique: true,
              name: "index_users_on_email_and_account_id",
              algorithm: :concurrently
  end
end
