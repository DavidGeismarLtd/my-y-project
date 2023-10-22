module Seed
  class CreateEditableFieldJob < ApplicationJob
    queue_as :default

    def perform(account_id:, page_id:, with_open_ai:, field_name:, field_config:, industry:, language_codes:)
      account = Account.find(account_id)
      page = Page.find(page_id)
      Seed::CreateEditableFieldService.call(
        account:,
        with_open_ai:,
        industry:,
        field_config:,
        page:,
        field_name:,
        language_codes:
      )
    end
  end
end
