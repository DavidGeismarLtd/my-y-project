# frozen_string_literal: true

class PaymentTransactionPolicy < ApplicationPolicy
  def export?
    is_current_account_owner_or_manager?
  end
end
