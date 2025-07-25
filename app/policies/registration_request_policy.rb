class RegistrationRequestPolicy < AdministrationPolicy
  def new?
    return false if user&.admin?

    true
  end

  def create?
    return false if user&.admin?

    true
  end

  def edit?
    false
  end

  def reject?
    user&.admin?
  end

  def approve_subject_to_payment?
    user&.admin?
  end

  def approve?
    user&.admin?
  end

  def export?
    current_account_owner_or_manager?
  end
end
