module Yunoo
  class PathsStepPolicy < BasePolicy
    def show_step?
      return true if user.admin?

      return if user.admin?

      user.has_access_to_learning_item?(record.path)
    end
  end
end
