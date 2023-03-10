# frozen_string_literal: true

module ThreeSixtyLearning
  class ProgramPolicy < BasePolicy
    def edit?
      super && is_account_manager?
    end

    def update?
      super && is_account_manager?
    end

    def destroy_image_cover?
      super && is_account_manager?
    end
  end
end
