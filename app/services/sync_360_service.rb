# frozen_string_literal: true

# class responsible for syncing yunoo programs with 360
class Sync360Service
  def self.call(account_id = nil)
    Rails.logger.info 'Starting sync 360 --> yunoo'
    account = Account.find(account_id)
    account.sync_all_remote_resources
    Rails.logger.info 'Finished sync 360 --> yunoo'
  end
end
