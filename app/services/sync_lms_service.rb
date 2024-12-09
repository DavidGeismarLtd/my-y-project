# frozen_string_literal: true

# class responsible for syncing yunoo programs with 360
class SyncLmsService
  def self.call(account_id = nil)
    Rails.logger.info 'Starting sync LMS --> yunoo'
    account = Account.find(account_id)
    account.synchronise_remote_resources!
    Rails.logger.info 'Finished sync LMS --> yunoo'
  end
end
