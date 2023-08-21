class SubscriptionPolicy < AdministrationPolicy
  def create?
    false
  end

  def new?
    false
  end

  def update?
    false
  end
end
