class StripePolicy < ApplicationPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  %i[new create edit show update destroy index export].each do |method|
    define_method("#{method}?") do
      return ActsAsTenant.current_tenant.stripe_active
    end
  end
end
