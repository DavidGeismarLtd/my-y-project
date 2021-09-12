# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def masquerade_login?
    @user.super_admin?
  end
end
