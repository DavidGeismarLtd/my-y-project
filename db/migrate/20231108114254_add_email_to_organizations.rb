class AddEmailToOrganizations < ActiveRecord::Migration[7.0]
  def change
    add_column :organizations, :email, :string
    OrganizationOwner.find_each do |owner|
      owner.organization.update(email: owner.email) if owner.organization.present?
    end
  end
end
