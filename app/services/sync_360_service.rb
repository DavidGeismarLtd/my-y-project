# frozen_string_literal: true

# class responsible for syncing ecommerce-premium programs with 360
class Sync360Service
  LMS_RESOURCE_TYPES = [
    Program,
    Group,
    Session
  ].freeze

  def self.call
    Rails.logger.info 'Starting sync 360 --> ecommerce-premium'
    ActiveRecord::Base.transaction do
      sync_resources
    end
    Rails.logger.info 'Finished sync 360 --> ecommerce-premium'
    { success: 'Import Successfull' }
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
