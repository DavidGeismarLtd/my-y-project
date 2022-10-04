# frozen_string_literal: true

class GroupPolicy < ApplicationPolicy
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
