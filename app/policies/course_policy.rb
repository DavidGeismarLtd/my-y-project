# frozen_string_literal: true

class CoursePolicy < ApplicationPolicy
  def new?
    false
  end

  def create?
    false
  end

  def destroy?
    false
  end
end
