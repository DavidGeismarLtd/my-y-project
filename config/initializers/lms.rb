# frozen_string_literal: true

LMS_CLIENT = Learning360::Client.new do |learning_client|
  learning_client.api_key = ENV['LEARNING_API_KEY']
  learning_client.company_id = ENV['LEARNING_COMPANY_ID']
end.init!
