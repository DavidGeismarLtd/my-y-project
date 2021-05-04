class ImportLmsResourcesJob < ApplicationJob
  include Sidekiq::Worker
  queue_as :default
  sidekiq_options retry: false

  def perform(account_id)
    Sync360Service.call(account_id)
  end
end
