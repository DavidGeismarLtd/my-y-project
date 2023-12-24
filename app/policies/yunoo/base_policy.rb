# frozen_string_literal: true

module Yunoo
  class BasePolicy < AdministrationWithoutAclCheckPolicy
    %w[
      new?
      create?
      edit?
      update?
      destroy?
      index?
    ].each do |method|
      define_method(method) do
        super() && ActsAsTenant.current_tenant.lms_type_yunoo? && current_account_owner_or_manager?
      end
    end
  end
end
