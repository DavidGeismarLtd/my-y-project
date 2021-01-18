# frozen_string_literal: true

# class responsible for syncing zedental programs with 360
class Sync360ZedentalService
  LMS_RESOURCE_TYPES = [
    Program,
    Group
  ].freeze

  def self.call
    Rails.logger.info 'Starting sync 360 --> Zedental'
    ActiveRecord::Base.transaction { sync_resources }
    Rails.logger.info 'Finished sync 360 --> Zedental'
    { success: 'Import Successfull' }
    test_error
  rescue StandardError => e
    Sentry.capture_exception(e)
    { error: e.message }
  end

  def self.sync_resources
    LMS_RESOURCE_TYPES.each do |klass|
      klass.import_from_360.each do |lms_resource|
        klass.create_or_update_from_360(lms_resource)
      end
    end
  end
end
