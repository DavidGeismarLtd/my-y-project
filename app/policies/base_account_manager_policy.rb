class BaseAccountManagerPolicy < ApplicationPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def new?
    is_account_manager? || is_super_admin?
  end

  def update?
    is_account_manager? || is_super_admin?
  end

  def create?
    is_account_manager? || is_super_admin?
  end

  def destroy?
    is_account_manager? || is_super_admin?
  end

  def edit?
    is_account_manager? || is_super_admin?
  end

  def show?
    is_account_manager? || is_super_admin?
  end

  def index?
    ((@user.manager? || @user.account_owner?) && @user.account == ActsAsTenant.current_tenant) || is_super_admin?
  end
end
