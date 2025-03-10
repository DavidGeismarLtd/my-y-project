# frozen_string_literal: true

class RegistrationPolicy < AdministrationOnlyUpdatablePolicy

  def edit?
    false
  end

  def update?
    false
  end
  
  def statistics?
    return true if current_account_owner?

    return true if current_account_owner_or_manager_has_access_to?(:show)

    return true if record.user.id == @user.id

    return false unless @user.respond_to?(:organization)

    @user.organization.id == record.organization.id
  end

  def swap?
    return true if current_account_owner?

    return true if current_account_owner_or_manager_has_access_to?(:show)

    return false unless @user.respond_to?(:organization)

    @user.organization.id == record.organization.id
  end
end
