module PolicySupport
  extend ActiveSupport::Concern

  def current_account_owner_or_manager?
    current_account_manager? || current_account_owner?
  end

  def current_account_owner_or_manager_has_access_to?(method)
    return true if current_account_owner?

    current_account_manager? && user.has_acl_for(requested_resource, method)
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

  def user_admin_with_access_or_owns_organization?(method)
    user_owns_organization? || current_account_owner_or_manager_has_access_to?(method)
  end

  def user_owns_organization?
    return false unless user.organization_owner?

    # we should check if record respond_to organization_id
    target_organization_id = record.is_a?(Organization) ? record.id : record.organization_id

    user.organization.id == target_organization_id
  end

  def enterprise_features?
    record.account.has_enterprise_features
  end

  def enterprise_features_activated_for_tenant
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def requested_resource
    self.class.to_s.underscore.gsub('_policy', '').singularize
  end
end
