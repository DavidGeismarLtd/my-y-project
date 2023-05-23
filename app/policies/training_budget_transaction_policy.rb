# frozen_string_literal: true

class TrainingBudgetTransactionPolicy < ApplicationPolicy
  def new?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administrate)
  end

  def create?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administrate)
  end

  def index?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administrate)
  end

  def destroy?
    false
  end

  def edit?
    false
  end

  def update?
    false
  end
end
