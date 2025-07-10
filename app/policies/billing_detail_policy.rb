# frozen_string_literal: true

class BillingDetailPolicy < AdministrationOnlyUpdatablePolicy
  def index?
    false
  end
end
