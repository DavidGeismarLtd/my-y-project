# frozen_string_literal: true

module Moodle
  class BasePolicy < AdministrationOnlyUpdatableWithoutAclCheckPolicy
    %w[
      new?
      create?
      edit?
      update?
      destroy?
      index?
    ].each do |method|
      define_method(method) do
        super() && ActsAsTenant.current_tenant.lms_type_moodle?
      end
    end
  end
end
