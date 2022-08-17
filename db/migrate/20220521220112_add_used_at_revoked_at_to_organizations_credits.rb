class AddUsedAtRevokedAtToOrganizationsCredits < ActiveRecord::Migration[6.1]
  def change
    add_column :organization_credits, :used_at, :datetime
    add_column :organization_credits, :granted_at, :datetime
  end
end
