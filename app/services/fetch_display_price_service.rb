# this service is used to fetch the display price of a product
# in a specific currency
# either price_without_tax or price_with_tax
# returns a price_cents
class FetchDisplayPriceService < ApplicationService
  attr_accessor :product, :selected_currency_code, :default_currency_code, :quantity

  def initialize(product, selected_currency_code, quantity = 1)
    self.quantity = quantity
    self.product = product
    self.selected_currency_code = selected_currency_code
    self.default_currency_code = product.account.default_currency_code
    super()
  end

  def call
    if product.tiered_pricing?
      right_tier = product.tier_for_quantity(quantity)
      if product.display_price_kind == 'price_with_tax' && right_tier.price_with_tax_cents&.positive?
        return right_tier.price_with_tax_cents
      end

      return right_tier.price_without_tax_cents
    end

    if selected_currency_code == default_currency_code
      product.default_display_price_cents
    elsif price_currency&.price_without_tax_cents&.positive?
      if product.display_price_kind == 'price_with_tax' && price_currency.price_with_tax_cents&.positive?
        return price_currency.price_with_tax_cents
      end

      price_currency.price_without_tax_cents
    else
      # at the moment we need to do it everytime
      # that ensures we have the latest exchange rates
      # this is not ideal for performance but if we were to do it daily
      # it would be a challenge with the effemeral filesystem of heroku
      # and we would need to restart the app daily to update Money.bank in the initializer
      product.default_display_price.bank.update_rates
      begin
        product.default_display_price.exchange_to(selected_currency_code).cents
      rescue CurrencyUnavailable
        product.default_display_price_cents
      end
    end
  end

  def price_currency
    @price_currency ||= product.price_cents_currencies.find do |price_currency|
      price_currency.currency == selected_currency_code
    end
  end
end
