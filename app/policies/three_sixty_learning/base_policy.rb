# frozen_string_literal: true

module ThreeSixtyLearning
  class BasePolicy < ApplicationPolicy
    %w[
      new?
      create?
      edit?
      update?
      destroy?
      index?
    ].each do |method|
      define_method(method) do
        is_account_manager? && ActsAsTenant.current_tenant.lms_type_three_sixty_learning?
      end
    end
  end
end
