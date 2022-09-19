# frozen_string_literal: true

class EnterpriseFeaturesPolicy < ApplicationPolicy
  def new?
    enterprise_features_activated_for_tenant
  end

  def create?
    enterprise_features_activated_for_tenant
  end

  def edit?
    enterprise_features_activated_for_tenant
  end

  def index?
    enterprise_features_activated_for_tenant
  end

  def show?
    enterprise_features_activated_for_tenant
  end

  # def method_missing(_m, *_args)
  #   enterprise_features_activated_for_tenant
  # end

  def enterprise_features_activated_for_tenant
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def user_admin_or_owns_organization?
    (@user.admin? ||
      (@user.organization_owner? && @user.organization == record)
    )
  end
end
