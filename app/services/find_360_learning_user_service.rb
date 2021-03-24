# frozen_string_literal: true

class Find360LearningUserService
  def self.call(user)
    Rails.logger.info 'Find 360 Learning User'
    find_360_user(user)
  end

  def self.find_360_user(user)
    current_tenant.lms_client.get_user(user.email)
  rescue RuntimeError
    false
  end
end
