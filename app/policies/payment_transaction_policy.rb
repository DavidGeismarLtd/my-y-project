# frozen_string_literal: true

class PaymentTransactionPolicy < AdministrationOnlyUpdatablePolicy
  def edit?
    false
  end

  def new?
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def create?
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def index?
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def export
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def show?
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def update?
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def destroy?
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end
end
