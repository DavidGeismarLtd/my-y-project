# frozen_string_literal: true

class SkillPolicy < ApplicationPolicy
  # skills can only be created and destroyed through the LMS API
  def new
    binding.pry
    false
  end

  def create
    false
  end

  def destroy
    false
  end
end
