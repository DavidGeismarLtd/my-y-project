# frozen_string_literal: true

class BillingDetailPolicy < ApplicationPolicy
  def new?
    false
  end

  def create?
    false
  end
end
