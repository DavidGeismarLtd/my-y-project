# frozen_string_literal: true

class TrainingBudgetTransactionPolicy < ApplicationPolicy
  def new?
    return false unless enterprise_features_activated_for_tenant

    current_account_owner_or_manager_has_access_to?(:new)
  end

  def create?
    return false unless enterprise_features_activated_for_tenant

    current_account_owner_or_manager_has_access_to?(:create)
  end

  def index?
    return false unless enterprise_features_activated_for_tenant

    current_account_owner_or_manager_has_access_to?(:index)
  end

  def show?
    return false unless enterprise_features_activated_for_tenant

    current_account_owner_or_manager_has_access_to?(:show)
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
