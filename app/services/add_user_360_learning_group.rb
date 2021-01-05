class AddUserTo360LearningGroupService
  class << self
    def client
      @client ||= Learning360::Client.new do |learning_client|
        learning_client.api_key = ENV['LEARNING_API_KEY']
        learning_client.company_id = ENV['LEARNING_COMPANY_ID']
      end.init!
    end

    def call(group_id, email)
      client.add_user_to_group(group_id, email)
    end
  end
end
