# frozen_string_literal: true

class CustomerPolicy < ApplicationPolicy
  include MasqueradeSharedPolicy

  def destroy?
    user.super_admin? ||
      user.id == record.id ||
      user.manager? && record.account == user.account
  end
end
