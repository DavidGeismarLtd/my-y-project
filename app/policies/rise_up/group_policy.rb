# frozen_string_literal: true

module RiseUp
  class GroupPolicy < BasePolicy
    def index?
      false
    end
  end
end
