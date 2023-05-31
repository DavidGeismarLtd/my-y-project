# frozen_string_literal: true

module ThreeSixtyLearning
  class ProgramPolicy < BasePolicy
    def destroy_image_cover?
      super && is_account_manager?
    end

    def edit?
      false
    end

    def destroy?
      false
    end

    def update?
      false
    end
  end
end
