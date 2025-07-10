# frozen_string_literal: true

class OrganizationPolicy < ApplicationPolicy
  def new?
    return false unless enterprise_features_activated_for_tenant

    return true if @user.nil?

    current_account_owner_or_manager_has_access_to?(:new)
  end

  def administer?
    return false unless enterprise_features_activated_for_tenant

    current_account_owner_or_manager_has_access_to?(:administer)
  end

  def register_to_learning_items?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def create?
    return false unless enterprise_features_activated_for_tenant

    return true if @user.nil?

    current_account_owner_or_manager_has_access_to?(:create)
  end

  def edit?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    current_account_owner_or_manager_has_access_to?(:create)
  end

  def destroy?
    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:destroy)
  end

  def update?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:update)
  end

  def index?
    return false unless enterprise_features_activated_for_tenant

    current_account_owner_or_manager_has_access_to?(:index)
  end

  def registrations_for_learning_item?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def registrations_for_product?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def sessionable_sessions_details?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def validate_assignations?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def registrations_for_user?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def select_learning_items?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def show?
    return true if record == Organization

    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:show)
  end

  def upload_list?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def add_budget?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  def register_to_learning_item?
    return false unless record.lifecycle == 'live'

    return false unless enterprise_features_activated_for_tenant

    user_admin_with_access_or_owns_organization?(:administer)
  end

  class Scope < OrganizationPolicy
    attr_reader :user, :scope

    def initialize(user, scope)
      @user  = user
      @scope = scope
    end

    def resolve
      if @user.organization_owner?
        @scope.where(user: @user)
      elsif @user.admin?
        @scope.all
      end
    end
  end
end
