# frozen_string_literal: true

class PaymentTransactionPolicy < AdministrationOnlyUpdatablePolicy
  def edit?
    false
  end
end
