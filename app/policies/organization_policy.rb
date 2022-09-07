# frozen_string_literal: true

class OrganizationPolicy < EnterpriseFeaturesPolicy
  def new?
    (super() && @user.nil?) ||
      (super() && @user.admin?)
  end

  def create?
    super()
  end

  def index?
    super() && @user.admin?
  end

  def enrollment_recap?
    super() && user_admin_or_owns_organization?
  end

  def upload_list?
    super() && user_admin_or_owns_organization?
  end

  def register_collaborator_to_learning_items?
    super() && user_admin_or_owns_organization?
  end

  def register_collaborators_to_learning_item?
    super() && user_admin_or_owns_organization?
  end

  def show?
    (
      super() && user_admin_or_owns_organization?
    ) || @user.nil?
  end

  def add_budget?
    super() && user_admin_or_owns_organization?
  end

  def index?
    super() && @user.present?
  end

  class Scope < OrganizationPolicy
    attr_reader :user, :scope

    def initialize(user, scope)
      @user  = user
      @scope = scope
    end

    def resolve
      if @user.organization_owner?
        @scope.where(user: @user)
      elsif @user.admin?
        @scope.all
      end
    end
  end
end
