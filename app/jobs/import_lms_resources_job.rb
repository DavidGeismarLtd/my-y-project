class ImportLmsResourcesJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(account_id)
    account = Account.find(account_id)
    account.synchronise_remote_resources_with_transaction!
  end
end
