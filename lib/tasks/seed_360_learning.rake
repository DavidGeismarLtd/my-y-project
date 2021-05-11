# frozen_string_literal: true

# TODO: add logs
namespace :lms do
  desc 'Sync 360 to yunoo'
  task seed_360_learning: :environment do
    LMS_CLIENT = Learning360::Client.new do |learning_client|
      learning_client.api_key = ENV['LEARNING_API_KEY']
      learning_client.company_id = ENV['LEARNING_COMPANY_ID']
    end.init!

    100.times do
    end 
  end
end
