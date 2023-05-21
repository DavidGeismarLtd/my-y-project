# frozen_string_literal: true

# will se later
class CollaboratorPolicy < EnterpriseFeaturesPolicy
  def create?
    super() && (@user.admin? || @user.organization_owner?)
  end
end
