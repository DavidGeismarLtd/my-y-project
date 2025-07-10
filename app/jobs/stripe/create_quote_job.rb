module Stripe
  class CreateQuoteJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(quote_id)
      quote = ::Quote.find(quote_id)
      ::Stripe::CreateQuoteService.call(quote:)
    end
  end
end
