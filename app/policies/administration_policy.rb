class AdministrationPolicy < ApplicationPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  %i[new create edit show update destroy index export].each do |method|
    define_method("#{method}?") do
      return true if current_account_owner?

      current_account_owner_or_manager? && user.has_acl_for(requested_resource, method)
    end
  end

  private

  def requested_resource
    self.class.to_s.underscore.gsub('_policy', '')
  end
end
