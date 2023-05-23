# frozen_string_literal: true

class OrganizationsUserPolicy < ApplicationPolicy
  def destroy?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administrate)
  end
end
