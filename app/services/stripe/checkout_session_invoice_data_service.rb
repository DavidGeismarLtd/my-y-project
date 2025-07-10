module Stripe
  class CheckoutSessionInvoiceDataService < ApplicationService
    attr_accessor :user, :account, :stripe_products_metadata

    def initialize(account:, user:, stripe_products_metadata:)
      self.user = user
      self.account = account
      self.stripe_products_metadata = stripe_products_metadata
      super()
    end

    def call
      account
        .stripe_invoice_data
        .symbolize_keys
        .merge!(generic_invoice_data)
    end

    private

    def generic_invoice_data
      {
        description: training_details,
        metadata: {
          billing_reason: 'yunoo_checkout_session',
          account_id: account.id,
          user_id: user.id,
          user_locale: I18n.locale,
          products: stripe_products_metadata.to_json
        }
      }
    end

    def training_details
      stripe_products_metadata.map do |product_metadata|
        # if the GlobaId locator returns a session group -> print all the sessions
        learning_item = GlobalID::Locator.locate(product_metadata["learning_item_global_id"])
        product = ::Product.find(product_metadata["product_id"])
        next unless learning_item && product

        "#{learning_item_denomination(learning_item)} (#{humanize_product_duration_in_hours(product.duration_in_minutes)})"
        
      end.compact.join("\n")
    end

    def humanize_product_duration_in_hours(minutes)
      hours = minutes / 60
      remaining_minutes = minutes % 60
    
      formatted_hours = hours.positive? ? "#{hours}h" : ""
      formatted_minutes = remaining_minutes.positive? ? "#{remaining_minutes}min" : ""
    
      # Ensure proper spacing if both are present
      [formatted_hours, formatted_minutes].reject(&:empty?).join("")
    end

    def learning_item_denomination(learning_item)
      case learning_item.class.to_s
      when "RiseUp::SessionGroup"
        learning_item.sessions.map do |session|
          "- #{session.lms_name}"
        end.compact.join("\n")
      else
        learning_item.lms_name
      end
    end
  end
end
