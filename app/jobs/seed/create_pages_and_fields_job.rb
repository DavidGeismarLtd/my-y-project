module Seed
  class CreatePagesAndFieldsJob < ApplicationJob
    retry_on Redis::ConnectionError, wait: 1.minute, attempts: 3
    queue_as :default

    def perform(account_id:, with_open_ai:, industry:, language_codes:, maglev_theme: nil)
      account = Account.find(account_id)
      Seed::CreatePagesAndFieldsService.call(
        account:,
        with_open_ai:,
        industry:,
        language_codes:,
        maglev_theme:
      )
    end
  end
end
