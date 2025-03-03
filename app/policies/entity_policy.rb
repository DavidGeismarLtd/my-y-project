class EntityPolicy < AdministrationPolicy
  %i[new create edit update destroy export].each do |method|
    define_method("#{method}?") do
      ActsAsTenant.current_tenant.entity_enabled && super()
    end

    def index?
      ActsAsTenant.current_tenant.entity_enabled
    end

    def show?
      ActsAsTenant.current_tenant.entity_enabled
    end
  end
end
