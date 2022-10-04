# frozen_string_literal: true

class ProgramPolicy < ApplicationPolicy
  def new?
    false
  end

  def create?
    false
  end

  def destroy?
    false
  end

  def destroy_image_cover?
    is_account_manager? || is_super_admin?
  end
end
