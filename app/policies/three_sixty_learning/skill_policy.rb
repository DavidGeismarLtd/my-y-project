# frozen_string_literal: true

module ThreeSixtyLearning
  class SkillPolicy < BasePolicy
    # skills can only be created and destroyed through the LMS API
    def edit?
      super && is_account_manager?
    end

    def update?
      super && is_account_manager?
    end
  end
end
