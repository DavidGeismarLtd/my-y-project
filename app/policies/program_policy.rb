# frozen_string_literal: true

class ProgramPolicy < ApplicationPolicy
  def destroy_image_cover?
    is_account_manager? || is_super_admin?
  end
end
