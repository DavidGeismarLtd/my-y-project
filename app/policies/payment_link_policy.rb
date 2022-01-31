# frozen_string_literal: true

class PaymentLinkPolicy < ApplicationPolicy
  def checkout?
    return true if @user.nil?

    false if @user.admin?
  end
end
