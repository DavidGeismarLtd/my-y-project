module Tenantable
  extend ActiveSupport::Concern
  included do
    belongs_to :account
    acts_as_tenant(:account)
  end

  def account
    if Rails.env.test?
      super
    else
      ActsAsTenant.current_tenant || super
    end
  end
end
