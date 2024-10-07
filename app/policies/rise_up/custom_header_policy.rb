# frozen_string_literal: true

module RiseUp
  class CustomHeaderPolicy < BasePolicy
    def new?
      true
    end

    def edit?
      true
    end

    def update?
      true
    end

    def destroy?
      true
    end

    def create?
      true
    end
  end
end
