# frozen_string_literal: true

module ThreeSixtyLearning
  class PathPolicy < BasePolicy
    def index?
      false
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
