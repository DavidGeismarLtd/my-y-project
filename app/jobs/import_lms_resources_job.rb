class ImportLmsResourcesJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(account_id)
    account = Account.find(account_id)
    account.sync_all_remote_resources
  end
end
