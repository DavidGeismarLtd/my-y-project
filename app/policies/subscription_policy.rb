class SubscriptionPolicy < AdministrationPolicy
  def create?
    return false unless ActsAsTenant.current_tenant.stripe_active

    false
  end

  def new?
    return false unless ActsAsTenant.current_tenant.stripe_active

    false
  end

  def index?
    return false unless ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def update?
    return false unless ActsAsTenant.current_tenant.stripe_active

    false
  end
end
