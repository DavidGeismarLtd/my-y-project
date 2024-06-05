class QuotePolicy < AdministrationPolicy
  def new?
    return false unless ActsAsTenant.current_tenant.stripe_active

    return false if user&.admin?

    true
  end

  def index?
    return false unless ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def create?
    return false unless ActsAsTenant.current_tenant.stripe_active

    return false if user&.admin?

    true
  end

  def show?
    return false unless ActsAsTenant.current_tenant.stripe_active

    return true if record.is_a?(Class)

    record.user == user || super
  end

  def accept_quote?
    return false unless ActsAsTenant.current_tenant.stripe_active

    record.user == user
  end

  def cancel_quote?
    return false unless ActsAsTenant.current_tenant.stripe_active

    record.user == user
  end
end
