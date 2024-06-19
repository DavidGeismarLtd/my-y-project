class CatalogPolicy < AdministrationPolicy
  def show?
    true
  end

  def destroy?
    return false if record.is_default

    super()
  end
end
