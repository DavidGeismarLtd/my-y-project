# frozen_string_literal: true

class RegistrationPolicy < ApplicationPolicy
  def registration_details?
    true
  end

  def export?
    is_account_manager? || is_super_admin?
  end
end
