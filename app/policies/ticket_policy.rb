class TicketPolicy < ApplicationPolicy
  def index?
    binding.pry
    administrator.ownable_account.premium?
  end

  def show?
    administrator.ownable_account.premium?
  end

  def create?
    administrator.ownable_account.premium?
  end

  def new?
    administrator.ownable_account.premium?
  end
end
