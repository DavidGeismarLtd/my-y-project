# frozen_string_literal: true

module RiseUp
  class GroupPolicy < BasePolicy
    def index?
      false
    end

    def edit?
      false
    end

    def update?
      false
    end
  end
end
