# frozen_string_literal: true

class AppStylePolicy < ApplicationPolicy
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
