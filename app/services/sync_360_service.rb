# frozen_string_literal: true

# class responsible for syncing yunoo programs with 360
class Sync360Service
  LMS_RESOURCE_TYPES = [
    Course,
    Skill,
    Group,
    Program,
    Session
  ].freeze

  def self.call(account_id = nil)
    Rails.logger.info 'Starting sync 360 --> yunoo'
    ActiveRecord::Base.transaction do
      sync_resources(account_id)
    end
    Rails.logger.info 'Finished sync 360 --> yunoo'
  end

  def self.sync_resources(account_id)
    account = Account.find(account_id)
    LMS_RESOURCE_TYPES.each do |klass|
      klass.absent_from_lms(account_id).destroy_all
      klass.import_from_360(account_id).each do |lms_resource|
        Mobility.with_locale account.default_locale do
          klass.create_or_update_from_360(lms_resource)
        end
      end
    end
  end
end
