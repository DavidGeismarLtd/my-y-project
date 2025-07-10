module Yunoo
  class PathsStepPolicy < BasePolicy
    def show_step?
      return false unless ActsAsTenant.current_tenant.lms_type_yunoo?

      return true if user.admin?

      user.has_access_to_learning_item?(record.path)
    end
  end
end
