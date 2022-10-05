# frozen_string_literal: true

# base policy
class ApplicationPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def new?
    false
  end

  def update?
    false
  end

  def create?
    false
  end

  def destroy?
    false
  end

  def edit?
    false
  end

  def show?
    is_account_manager? || is_super_admin?
  end

  def index?
    ((@user.manager? || @user.account_owner?) && @user.account == ActsAsTenant.current_tenant) || is_super_admin?
  end

  %i[customer? manager? account_owner? super_admin?].each do |role|
    define_method(role) { @user && @user.send(role) }
  end

  def non_admin?
    @user.nil? || customer?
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
