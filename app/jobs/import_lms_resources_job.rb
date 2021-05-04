class ImportLmsResourcesJob < ApplicationJob
  include Sidekiq::Worker
  queue_as :default
  sidekiq_options retry: false

  def perform(account_id)
    service = Sync360Service.call(account_id)
  rescue StandardError => e
    if Rails.env.production?
      Sentry.capture_exception(e)
    else
      raise e
    end
  end
end
