# frozen_string_literal: true

class OrganizationPolicy < ApplicationPolicy
  def new?
    @user.nil?
  end

  def create?
    true
  end

  def index?
    @user.admin?
  end

  def upload_collaborators?
    @user.admin? || (@user.organization_owner? && @user.organization == record)
  end

  def register_collaborator_to_learning_items?
    @user.admin? || (@user.organization_owner? && @user.organization == record)
  end

  def register_collaborators?
    @user.admin? || (@user.organization_owner? && @user.organization == record)
  end

  def show?
    @user.admin? || (@user.organization_owner? && @user.organization == record)
  end

  def add_budget?
    @user.admin? || (@user.organization_owner? && @user.organization == record)
  end

  def index?
    @user.present?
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
