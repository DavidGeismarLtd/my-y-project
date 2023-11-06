class QuotePolicy < AdministrationPolicy
  def accept_quote?
    record.user == user
  end

  def cancel_quote?
    record.user == user
  end
end
