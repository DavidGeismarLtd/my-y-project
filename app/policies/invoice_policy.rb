# frozen_string_literal: true

class InvoicePolicy < AdministrationPolicy
  def update?
    false
  end

  def edit?
    false
  end

  def new?
    !user.admin?
  end

  def index?
    return ActsAsTenant.current_tenant.stripe_active

    super()
  end

  def create?
    false
  end
end
