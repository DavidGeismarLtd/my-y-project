# frozen_string_literal: true

module ThreeSixtyLearning
  class ProgramPolicy < ApplicationPolicy
    def edit?
      is_account_manager? || is_super_admin?
    end

    def update?
      is_account_manager? || is_super_admin?
    end

    def destroy_image_cover?
      is_account_manager? || is_super_admin?
    end
  end
end
