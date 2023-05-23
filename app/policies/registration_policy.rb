# frozen_string_literal: true

class RegistrationPolicy < ApplicationPolicy
  def registration_details?
    @user.organization.id == record.organization.id
  end

  def export?
    is_current_account_owner_or_manager?
  end
end
