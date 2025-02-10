class RegistrationRequestPolicy < AdministrationPolicy
  def new?
    return false if user&.admin?

    true
  end

  def create?
    return false if user&.admin?

    true
  end

  def accept?
    user&.admin?
  end
end
