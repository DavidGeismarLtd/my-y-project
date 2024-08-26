# frozen_string_literal: true

module CanvasInstructure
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
        super() && ActsAsTenant.current_tenant.lms_type_canvas_instructure?
      end
    end
  end
end
