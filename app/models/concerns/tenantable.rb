module Tenantable
  extend ActiveSupport::Concern
  included do
    belongs_to :account
    acts_as_tenant(:account)
  end

  def account
    ActsAsTenant.current_tenant || super
  end
end
