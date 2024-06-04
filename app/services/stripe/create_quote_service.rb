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
        locals: { quote: }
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
      @quote.pdf.attach(io: tempfile, filename: 'quote.pdf', content_type: 'application/pdf')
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
        # stripe_headers(account: @quote.account, requested_mode: stripe_mode)
      )
    end

    def finalize_stripe_quote(stripe_quote)
      Stripe::Quote.finalize_quote(
        stripe_quote.id,
        {},
        { api_key: stripe_account_api_key }
        # stripe_headers(account: @quote.account, requested_mode: stripe_mode)
      )
    end

    def stripe_quote_params
      {
        customer: find_or_create_stripe_customer,
        line_items:,
        metadata: build_metadata
      }
    end

    def build_metadata
      {
        quote_id: @quote.id,
        account_id: @quote.account.id,
        user_locale: I18n.locale,
        user_id: @quote.user.id,
        products: build_products_learning_items_metadata
      }
    end

    def build_products_learning_items_metadata
      quote.line_items.map do |line_item|
        product = ::Product.find(line_item.product_id)

        next unless product&.send("stripe_#{stripe_mode}_price_id")

        {
          product_id: line_item.product_id,
          learning_item_global_id: product.learning_item_global_id,
          quantity: line_item.quantity
        }
      end.to_json
    end

    def line_items
      quote.line_items.map do |line_item|
        product = ::Product.find(line_item.product_id)

        next unless product&.send("stripe_#{stripe_mode}_price_id")

        build_line_item(product, line_item.quantity)
      end.compact
    end

    def build_line_item(product, quantity)
      if product.acquisition_mode_tiered?
        volume_params(product, quantity)
      else
        payment_params(product, quantity)
      end
    end

    def payment_params(product, quantity)
      {
        price: product.send("stripe_#{stripe_mode}_price_id"),
        quantity:
      }
    end

    def volume_params(product, quantity)
      {
        quantity:,
        price_data: {
          product: product.send("stripe_#{stripe_mode}_product_id"),
          unit_amount_decimal: unit_amount_based_on_volume(product, quantity),
          currency: account.default_currency_code
        }
      }
    end

    def unit_amount_based_on_volume(product, quantity)
      # should fetch in the tiers based on the volume required
      # and return the unit_amount
      unit_amount = product.price_tiers.each do |tier|
        # if tier max is nil it means it's the last tier
        # and we should return the unit_amount
        return tier['price_without_tax_cents'] if tier['max'].nil?
        return tier['price_without_tax_cents'] if tier['min'] <= quantity.to_i && quantity.to_i <= tier['max']
      end
      return unit_amount if unit_amount

      raise 'No tier found'
    end

    def find_or_create_stripe_customer
      Stripe::FindOrCreateCustomerService.call(
        billing_detail: quote.billable.billing_detail,
        billable: quote.billable,
        stripe_mode:
      )
    end

    def stripe_mode
      raise 'No Products for quote' if products.empty?

      puts '-----------------------stripe_mode-----------------------'
      puts Stripe::PaymentModeService.call(
        products
      )
      puts '-----------------------stripe_mode-----------------------'
      puts '-----------------------products-----------------------'
      puts products.inspect
      puts '-----------------------products-----------------------'
      Stripe::PaymentModeService.call(
        products
      )
    end

    def products
      ::Product.find(
        quote.line_items.pluck(:product_id)
      )
    end
  end
end
