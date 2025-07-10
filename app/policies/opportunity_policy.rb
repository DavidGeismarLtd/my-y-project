class OpportunityPolicy < AdministrationPolicy
  def index?
    ActsAsTenant.current_tenant.name == "riseupcontent"
  end
end
