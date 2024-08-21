# frozen_string_literal: true

module <%= @lms_name.classify %>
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
        super() && ActsAsTenant.current_tenant.lms_type_<%= @lms_name.underscore %>?
      end
    end
  end
end