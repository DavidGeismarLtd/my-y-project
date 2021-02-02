# frozen_string_literal: true

class FindOrCreate360LearningUserService
  def self.call(user)
    Rails.logger.info 'Create 360 Learning User'
    find_or_create_360_user(user)
  end

  def self.find_or_create_360_user(user)
    Find360LearningUserService.call(user) || Create360LearningUserService.call(user)
  end
end
