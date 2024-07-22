module Quotes
  class AcceptStripeQuoteService < ApplicationService
    attr_accessor :quote, :stripe_account_api_key

    def initialize(quote:, stripe_account_api_key:)
      self.quote = quote
      self.stripe_account_api_key = stripe_account_api_key
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        quote.update!(stripe_data: stripe_quote, status: :accepted)
      end
      stripe_quote
    end

    private

    def stripe_quote
      @stripe_quote ||= ::Stripe::Quote.accept(quote.stripe_quote_id, {}, { api_key: stripe_account_api_key })
    end
  end
end
