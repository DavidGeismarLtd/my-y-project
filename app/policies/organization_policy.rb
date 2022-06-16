# frozen_string_literal: true

class OrganizationPolicy < ApplicationPolicy
  def show?
    @user.organization_owner? && @user.organization == record
  end
end
