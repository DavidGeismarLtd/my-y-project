class CatalogPolicy < AdministrationPolicy
  def show?
    true
  end

  # def index?
  #   ActsAsTenant.current_tenant.catalog_mode_multi?
  # end

  def new?
    ActsAsTenant.current_tenant.catalog_mode_multi?
  end

  def create?
    ActsAsTenant.current_tenant.catalog_mode_multi?
  end

  def destroy?
    return false if record.is_default

    super()
  end
end
