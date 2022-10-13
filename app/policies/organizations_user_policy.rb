# frozen_string_literal: true

class OrganizationsUserPolicy < EnterpriseFeaturesPolicy
  def destroy?
    enterprise_features_activated_for_tenant &&
      user_admin_or_owns_organization?
  end

  def user_admin_or_owns_organization?
    (@user.admin? ||
      (@user.organization_owner? && @user.organization == record.organization)
    )
  end
end
