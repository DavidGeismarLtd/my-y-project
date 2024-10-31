# frozen_string_literal: true

class AccountOwnerPolicy < AdministrationPolicy
  def edit?
    user.type == 'AccountOwner' && user.account.id = ActsAsTenant.current_tenant.id
  end

  def update?
    user.type == 'AccountOwner' && user.account.id = ActsAsTenant.current_tenant.id
  end

  def new?
    false
  end

  def create?
    false
  end

  def destroy?
    false
  end
end
