class UniqueEmailForNonCollaborators < ActiveRecord::Migration[7.2]
  disable_ddl_transaction! # safer on big tables

  def up
    # 1) Drop old index only if it exists (avoids error on reruns)
    if index_name_exists?(:users, "index_users_on_email_and_account_id")
      remove_index :users, name: "index_users_on_email_and_account_id"
    else
      say "Old index index_users_on_email_and_account_id already absent, skipping"
    end

    # 2) Add the new partial unique index only if not already present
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
