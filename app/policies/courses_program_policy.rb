# frozen_string_literal: true

class CoursesProgramPolicy < ApplicationPolicy
  def edit?
    is_account_manager? || is_super_admin?
  end

  def update?
    is_account_manager? || is_super_admin?
  end
end
