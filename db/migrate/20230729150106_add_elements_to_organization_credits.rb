class AddElementsToOrganizationCredits < ActiveRecord::Migration[7.0]
  def change
    add_column :organization_credits, :relative_expiration_duration_in_days, :integer
    add_column :organization_credits, :absolute_expiration_date, :date
    add_column :organization_credits, :kind, :string
    add_column :organization_credits, :swappable, :boolean, default: false
    add_column :organization_credits, :expired_at, :datetime
    OrganizationCredit.update_all(kind: 'product', swappable: false)
  end
end
