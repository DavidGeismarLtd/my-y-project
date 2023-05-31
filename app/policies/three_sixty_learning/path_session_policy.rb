# frozen_string_literal: true

module ThreeSixtyLearning
  class PathSessionPolicy < BasePolicy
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
