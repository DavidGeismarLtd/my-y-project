# frozen_string_literal: true

module RiseUp
  class CustomHeaderPolicy < AdministrationPolicy
    def new?
      return false unless ActsAsTenant.current_tenant.lms_type_rise_up?
      return false if ActsAsTenant.current_tenant.riseup_custom_headers_status_no_custom_header?

      true
    end

    def index?
      return false unless ActsAsTenant.current_tenant.lms_type_rise_up?
      return false if ActsAsTenant.current_tenant.riseup_custom_headers_status_no_custom_header?

      true
    end

    def edit?
      return false unless ActsAsTenant.current_tenant.lms_type_rise_up?
      return false if ActsAsTenant.current_tenant.riseup_custom_headers_status_no_custom_header?

      true
    end

    def update?
      return false unless ActsAsTenant.current_tenant.lms_type_rise_up?
      return false if ActsAsTenant.current_tenant.riseup_custom_headers_status_no_custom_header?

      true
    end

    def destroy?
      return false unless ActsAsTenant.current_tenant.lms_type_rise_up?
      return false if ActsAsTenant.current_tenant.riseup_custom_headers_status_no_custom_header?

      true
    end

    def create?
      return false unless ActsAsTenant.current_tenant.lms_type_rise_up?
      return false if ActsAsTenant.current_tenant.riseup_custom_headers_status_no_custom_header?

      true
    end
  end
end
