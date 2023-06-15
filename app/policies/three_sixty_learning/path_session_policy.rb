# frozen_string_literal: true

module ThreeSixtyLearning
  class PathSessionPolicy < BasePolicy
    def edit?
      true
    end

    def destroy?
      false
    end

    def update?
      true
    end
  end
end
