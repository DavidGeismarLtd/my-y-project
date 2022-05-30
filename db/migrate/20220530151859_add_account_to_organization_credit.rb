class AddAccountToOrganizationCredit < ActiveRecord::Migration[6.1]
  def change
    add_reference :organization_credits, :account, index: true
  end
end
