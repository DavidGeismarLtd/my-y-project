# frozen_string_literal: true

class CollaboratorPolicy < EnterpriseFeaturesPolicy
  def create?
    enterprise_features_activated_for_tenant && user_admin_or_owns_organization?
  end
end
