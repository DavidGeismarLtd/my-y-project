# frozen_string_literal: true

module ThreeSixtyLearning
  class GroupPolicy < BasePolicy
    def edit?
      false
    end

    def index?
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
