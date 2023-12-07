# frozen_string_literal: true

class BillingDetailPolicy < AdministrationOnlyUpdatablePolicy
  def index?
    !user.account.stripe_invoicing
  end
end
