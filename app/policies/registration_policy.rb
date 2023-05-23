# frozen_string_literal: true

class RegistrationPolicy < AdministrationOnlyUpdatablePolicy
  def registration_details?
    super() || @user.organization.id == record.organization.id
  end
end
