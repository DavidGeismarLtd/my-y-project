# frozen_string_literal: true

module RiseUp
  class PagePolicy < BasePolicy
    def new?
      true
    end

    def create?
      true
    end
  end
end
