# frozen_string_literal: true

class CartPolicy < ApplicationPolicy
  def add?
    return false if @user&.admin?

    true
  end
end
