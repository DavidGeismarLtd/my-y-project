# frozen_string_literal: true

class PaymentTransactionPolicy < ApplicationPolicy
  def new?
    false
  end

  def create?
    false
  end

  def destroy?
    false
  end
end
