module Stripe
  # error for no products
  class CreateQuoteService < ApplicationService
    include StripeSupport
    attr_accessor(
      :quote,
      :account
    )

    def initialize(quote:)
      self.quote = quote
      self.account = quote.account
      super()
    end

    def call
      stripe_quote = create_stripe_quote
      quote.update!(
        stripe_quote_id: stripe_quote.id,
        stripe_data: stripe_quote,
        status: stripe_quote.status,
        number: stripe_quote.number,
        expires_at: stripe_quote.expires_at,
        total_cents: stripe_quote.amount_total,
        total_discount_cents: stripe_quote.total_details.amount_discount,
        total_tax_cents: stripe_quote.total_details.amount_tax,
        subtotal_cents: stripe_quote.amount_subtotal
      )
      stripe_quote = finalize_stripe_quote(stripe_quote)
      quote.update!(
        stripe_quote_id: stripe_quote.id,
        stripe_data: stripe_quote,
        status: stripe_quote.status
      )
      attach_pdf_to_quote
      broadcast_quote(quote)
      # when the quote is successfully attached we should message action cable
      send_quote_to_customer
    end

    def broadcast_quote(quote)
      Turbo::StreamsChannel.broadcast_replace_to(
        "quote_#{quote.id}",
        target: "quote_details_#{quote.id}",
        partial: 'quotes/details',
        locals: { quote:, account:}
      )
    end

    # we must have the connected account api_keys here
    def stripe_account_api_key
      @stripe_api_key ||= if @quote.account.demo?
                            puts '-----------------------DEMO-----------------------'
                            puts @account.global_config.test_stripe_account_api_key
                            puts '-----------------------DEMO-----------------------'
                            @account.global_config.test_stripe_account_api_key
                          else
                            @account.global_config.live_stripe_account_api_key
                          end
    end

    def attach_pdf_to_quote
      tempfile = Tempfile.new(['stripe_quote', '.pdf'])
      tempfile.binmode
      stripe_quote = Stripe::Quote.retrieve(
        @quote.stripe_quote_id,
        { api_key: stripe_account_api_key }
      )
      stripe_quote.pdf do |chunk|
        tempfile.write(chunk)
      end
      tempfile.rewind
      @quote.pdf_record.attach(io: tempfile, filename: 'quote.pdf', content_type: 'application/pdf')
      tempfile.close
      tempfile.unlink
    end

    private

    def send_quote_to_customer
      QuoteMailer.with(quote: @quote).send_quote.deliver_now
    end

    def create_stripe_quote
      Stripe::Quote.create(
        stripe_quote_params,
        { api_key: stripe_account_api_key }
      )
    end

    def finalize_stripe_quote(stripe_quote)
      Stripe::Quote.finalize_quote(
        stripe_quote.id,
        {},
        { api_key: stripe_account_api_key }
      )
    end

    def stripe_quote_params
      Stripe::Quotes::BuildParamsService.call(quote:, stripe_mode:)
    end

    def stripe_mode
      # this should not be handled here
      # raise 'No Products for quote' if products.empty?

      @stripe_mode ||= Stripe::PaymentModeService.call(products)
    end

    def products
      ::Product.find(
        quote.line_items.pluck(:product_id)
      )
    end
  end
end
