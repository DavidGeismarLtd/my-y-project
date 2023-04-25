# frozen_string_literal: true

# class responsible for syncing yunoo programs with 360
class SyncLmsService
  def self.call(account_id = nil)
    Rails.logger.info 'Starting sync 360 --> yunoo'
    account = Account.find(account_id)
    account.synchronise_remote_resources_with_transaction!
    Rails.logger.info 'Finished sync 360 --> yunoo'
  end
end
