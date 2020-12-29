# frozen_string_literal: true
# class responsible for syncing zedental programs with 360
class Create360LearningUserService
  def self.client
    @client ||= Learning360::Client.new do |learning_client|
      learning_client.api_key = ENV['LEARNING_API_KEY']
      learning_client.company_id = ENV['LEARNING_COMPANY_ID']
    end.init!
  end

  def self.call(user)
    Rails.logger.info 'Create 360 Learning User'
    create_360_user(user)
  end

  private

  def self.create_360_user(user)
    client.create_or_invite_user(
      mail: user.email,
      firstName: user.first_name,
      lastName: user.last_name,
      sendCredentials: true
    )
  end
end
