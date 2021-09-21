# frozen_string_literal: true

class CoursesProgramPolicy < ApplicationPolicy
  def index?
    false
  end
end
