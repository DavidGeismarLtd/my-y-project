# frozen_string_literal: true

class AppStylePolicy < ApplicationPolicy
  def update?
    is_account_manager? || is_super_admin?
  end

  def edit?
    is_account_manager? || is_super_admin?
  end
end
