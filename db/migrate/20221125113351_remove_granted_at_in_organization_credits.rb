class RemoveGrantedAtInOrganizationCredits < ActiveRecord::Migration[6.1]
  def change
    remove_column :organization_credits, :granted_at, :datetime
  end
end
