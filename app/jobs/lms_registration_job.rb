# TODO: CHECK IF NEEDED
class LmsRegistrationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(user_id, session_ids, payment_transaction_id, user_locale)
    LmsRegistrationService.call(
      user_id:,
      session_ids:,
      payment_transaction_id:,
      user_locale:
    ).perform
  end
end
