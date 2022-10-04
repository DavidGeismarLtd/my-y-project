# frozen_string_literal: true

class BillingDetailPolicy < ApplicationPolicy
  def new?
    false
  end

  def create?
    false
  end

  def edit?
    is_account_manager? || is_super_admin?
  end

  def update?
    is_account_manager? || is_super_admin?
  end
end
