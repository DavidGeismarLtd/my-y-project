# frozen_string_literal: true

# base policy
class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def new?
    is_account_manager?
  end

  def update?
    is_account_manager?
  end

  def create?
    is_account_manager?
  end

  def destroy?
    is_account_manager?
  end

  def show?
    is_account_manager?
  end

  def index?
    (@user.manager? || @user.account_owner?) && @user.account == ActsAsTenant.current_tenant
  end

  def edit?
    is_account_manager?
  end

  def is_account_manager?
    (@user.manager? || @user.account_owner?) && @user.account == record.account
  end

  class Scope
    attr_reader :user, :scope

    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.all
    end
  end
end
