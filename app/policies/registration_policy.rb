# frozen_string_literal: true

class RegistrationPolicy < ApplicationPolicy
  def registration_details?
    true
  end
end
