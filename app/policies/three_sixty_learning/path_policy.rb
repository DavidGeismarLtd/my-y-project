# frozen_string_literal: true

module ThreeSixtyLearning
  class PathPolicy < ApplicationPolicy
    def edit?
      is_account_manager? || is_super_admin?
    end

    def update?
      is_account_manager? || is_super_admin?
    end
  end
end
