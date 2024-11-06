class AdministrationWithoutAclCheckPolicy < ApplicationPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  %i[new create edit show update destroy index export].each do |method|
    define_method("#{method}?") do
      return false if user.is_a?(Customer)

      current_account_owner_or_manager?
    end
  end

  private

  def requested_resource
    self.class.to_s.underscore.gsub('_policy', '')
  end
end
