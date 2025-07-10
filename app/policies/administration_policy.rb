class AdministrationPolicy < ApplicationPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  %i[new create edit show update destroy index export].each do |method|
    define_method("#{method}?") do
      # return false if ActsAsTenant.current_tenant.riseup_custom_headers_only
      return false if user.is_a?(Customer)

      return true if current_account_owner?

      current_account_owner_or_manager_has_access_to?(method)
    end
  end
end
