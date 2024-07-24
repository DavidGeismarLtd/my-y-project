# frozen_string_literal: true

# will se later
class CollaboratorPolicy < ApplicationPolicy
  def create?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:create)
  end

  def edit?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:edit)
  end

  def update?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:update)
  end
end
