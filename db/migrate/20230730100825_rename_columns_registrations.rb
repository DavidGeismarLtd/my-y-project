class RenameColumnsRegistrations< ActiveRecord::Migration[7.0]
  def change
    rename_column :registrations, :granted_at, :last_granted_at
    rename_column :registrations, :revoked_at, :last_revoked_at
  end
end
