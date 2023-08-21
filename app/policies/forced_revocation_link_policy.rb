class ForcedRevocationLinkPolicy < ApplicationPolicy
  def edit?
    record.status == 'unfullfilled' &&
      record.organization.organization_owner == user
  end

  def update?
    record.status == 'unfullfilled' &&
      record.organization.organization_owner == user
  end
end
