# frozen_string_literal: true
# class responsible for syncing zedental programs with 360

class Sync360ZedentalService
  def self.client
    @client ||= Learning360::Client.new do |learning_client|
      learning_client.api_key = ENV['LEARNING_API_KEY']
      learning_client.company_id = ENV['LEARNING_COMPANY_ID']
    end.init!
  end

  def self.call
    Rails.logger.info 'Starting sync 360 --> Zedental'
    Rails.logger.info 'Starting syncing 360 --> Zedental'
    ActiveRecord::Base.transaction do
      sync_programs
      sync_groups
    end
    Rails.logger.info 'Finished sync 360 --> Zedental'
    { success: 'Import Successfull'}
  rescue StandardError => e
    Sentry.capture_exception(e)
    { error: e.message }
  end

  def self.sync_programs
    Program.import_from_360(client).each do |lms_program|
      Program.create_or_update_from_360(lms_program)
    end
  end

  def self.sync_groups
    Group.import_from_360(client).each do |lms_group|
      Group.create_or_update_from_360(lms_group, client)
    end
  end
end
