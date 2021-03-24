# frozen_string_literal: true

# class responsible for syncing ecommerce-premium programs with 360
class Create360LearningUserService
  def self.call(user)
    Rails.logger.info 'Create 360 Learning User'
    create_360_user(user)
  end

  def self.create_360_user(user)
    current_tenant.lms_client.create_or_invite_user(
      mail: user.email,
      firstName: user&.first_name,
      lastName: user&.last_name,
      sendCredentials: true
    )
  rescue RuntimeError => e
    raise e unless %w[user_already_exists invitation_already_exists].include?(e.message)
  end
end
