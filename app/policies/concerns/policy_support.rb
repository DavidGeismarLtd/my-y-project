module PolicySupport
  extend ActiveSupport::Concern

  def current_account_owner_or_manager?
    current_account_manager? || current_account_owner?
  end

  def current_account_manager?
    if record.is_a?(Class) || record.is_a?(Symbol)
      user.manager? && user.account == ActsAsTenant.current_tenant
    else
      user && user.manager? && user.account == record.account
    end
  end

  def current_account_owner?
    if record.is_a?(Class) || record.is_a?(Symbol)
      user.account_owner? && user.account == ActsAsTenant.current_tenant
    else
      user && user.account_owner? && user.account == record.account
    end
  end

  def user_admin_or_owns_organization?
    is_current_account_owner_or_manager? ||
      user_owns_organization?
  end

  def user_owns_organization?
    user.organization_owner? && user.organization == record
  end

  def enterprise_features?
    record.account.has_enterprise_features?
  end
end
