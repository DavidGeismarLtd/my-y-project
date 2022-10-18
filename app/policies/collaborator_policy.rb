# frozen_string_literal: true

class CollaboratorPolicy < EnterpriseFeaturesPolicy
  def create?
    super() && (@user.admin? || @user.organization_owner?)
  end
end
