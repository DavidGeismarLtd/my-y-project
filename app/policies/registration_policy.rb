# frozen_string_literal: true

class RegistrationPolicy < AdministrationOnlyUpdatablePolicy
  def registration_details?
    return true if current_account_owner?

    return true if current_account_owner_or_manager_has_access_to?(:show)

    @user.organization.id == record.organization.id
  end
end
