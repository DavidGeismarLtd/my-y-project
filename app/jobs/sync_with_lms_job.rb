class SyncWithLmsJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(account_id)
    SyncLmsService.call(account_id)
  end
end
