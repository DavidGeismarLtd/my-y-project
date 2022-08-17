# frozen_string_literal: true

class EnterpriseFeaturesPolicy < ApplicationPolicy
  def new?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def create?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def edit?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def index?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def upload_collaborators?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def register_collaborator_to_learning_items?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def register_collaborators_to_learning_item?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def show?
    ActsAsTenant.current_tenant.has_enterprise_features
  end

  def add_budget?
    ActsAsTenant.current_tenant.has_enterprise_features
  end
end
