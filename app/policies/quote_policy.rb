class QuotePolicy < AdministrationPolicy
  def new?
    return false if user&.admin?

    true
  end

  def show?
    return true if record.is_a?(Class)

    record.user == user || super
  end

  def accept_quote?
    record.user == user
  end

  def cancel_quote?
    record.user == user
  end
end
