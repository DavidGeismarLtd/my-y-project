# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def masquerade_login?
    @user.super_admin?
  end

  def masquerade?
    return false if non_admin? || @record.nil?

    return true if @user.super_admin?

    @user.account_id == @record.account_id
  end

  def non_admin?
    !@user || @user.customer?
  end
end
