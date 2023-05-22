class AdministrationOnlyUpdatableWithoutAclCheckPolicy < AdministrationPolicy
  def new?
    false
  end

  def create?
    false
  end

  def destroy?
    false
  end
end
