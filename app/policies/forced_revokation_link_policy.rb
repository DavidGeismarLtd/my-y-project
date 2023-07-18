class ForcedRevokationLinkPolicy < ApplicationPolicy
  def edit?
    record.organization.organization_owner == user
  end

  def update?
    record.organization.organization_owner == user
  end
end
