# frozen_string_literal: true

module ThreeSixtyLearning
  class PathSessionPolicy < BasePolicy
    def edit?
      super && is_account_manager?
    end

    def update?
      super && is_account_manager?
    end
  end
end
