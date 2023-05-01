class SubscriptionPolicy < BaseAccountManagerPolicy
  def new?
    false
  end

  def edit?
    false
  end

  def update?
    false
  end

  def destroy?
    false
  end

  def create?
    false
  end
end
