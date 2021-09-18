module MasqueradeSharedPolicy
  extend ActiveSupport::Concern

  def masquerade?
    super_admin? && record_masqueradable?
  end

  def record_masqueradable?
    @record && !@record.super_admin?
  end

  included do
    alias_method :masquerade_login?, :masquerade?
  end
end
