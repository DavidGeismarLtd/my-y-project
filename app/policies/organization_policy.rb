# frozen_string_literal: true

class OrganizationPolicy < EnterpriseFeaturesPolicy
  def new?
    (super() && @user.nil?) ||
      (super() && @user.admin?)
  end

  def create?
    true
  end

  def destroy?
    is_account_manager? || is_super_admin?
  end

  def update?
    super() || @user.admin?
  end

  def index?
    super() && @user.admin?
  end

  def enrolled_in_learning_item?
    user_admin_or_owns_organization?
  end

  def sessionable_sessions_details?
    user_admin_or_owns_organization?
  end

  def validate_assignations?
    user_admin_or_owns_organization?
  end

  def collaborator_registrations_modal?
    user_admin_or_owns_organization?
  end

  def select_learning_items?
    user_admin_or_owns_organization?
  end

  def show?
    super() && user_admin_or_owns_organization?
  end

  def upload_list?
    enterprise_features_activated_for_tenant && user_admin_or_owns_organization?
  end

  def add_budget?
    enterprise_features_activated_for_tenant && user_admin_or_owns_organization?
  end

  def register_to_learning_item?
    enterprise_features_activated_for_tenant && user_admin_or_owns_organization?
  end

  def register_to_learning_items?
    enterprise_features_activated_for_tenant && user_admin_or_owns_organization?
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
