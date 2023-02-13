# frozen_string_literal: true

module ThreeSixtyLearning
  class SkillPolicy < ApplicationPolicy
    # skills can only be created and destroyed through the LMS API
    def edit?
      is_account_manager? || is_super_admin?
    end

    def update?
      is_account_manager? || is_super_admin?
    end
  end
end
