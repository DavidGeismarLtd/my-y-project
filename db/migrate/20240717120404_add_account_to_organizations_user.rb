class AddAccountToOrganizationsUser < ActiveRecord::Migration[7.0]
  def change
    add_reference :organizations_users, :account, foreign_key: true
    OrganizationsUser.find_each do |organization_user|
      if organization_user.organization
        if Organization.find(organization_user.organization_id)
          organization_user.update(account: organization_user.organization.account)
        else
          organization_user.destroy
        end
      elsif organization_user.user
        if User.find(organization_user.user_id)
          organization_user.update(account: organization_user.user.account)
        else
          organization_user.destroy
        end
      else
        organization_user.destroy
      end
    end

    
    OrganizationsUser.where(account: nil).destroy_all
    # not null
    change_column_null :organizations_users, :account_id, false
  end
end
