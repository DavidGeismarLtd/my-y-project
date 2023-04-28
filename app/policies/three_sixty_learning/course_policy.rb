# frozen_string_literal: true

# TODO: complete review of all policies
# how do I combine base policy + account manager...

module ThreeSixtyLearning
  class CoursePolicy < BasePolicy
    def edit?
      super && is_account_manager?
    end

    def update?
      super && is_account_manager?
    end
  end
end
