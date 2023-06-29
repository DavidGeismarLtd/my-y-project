# this service is used to fetch the display price of a product
# in a specific currency
# either price_without_tax or price_with_tax
# returns a price_cents
class FetchDisplayPriceService < ApplicationService
  attr_accessor :product, :selected_currency_code, :default_currency_code

  def initialize(product, selected_currency_code)
    self.product = product
    self.selected_currency_code = selected_currency_code
    self.default_currency_code = product.account.default_currency_code
    super()
  end

  def call
    if selected_currency_code == default_currency_code
      product.default_display_price_cents
    elsif price_cents_currencies&.dig(selected_currency_code, 'price_without_tax_cents')&.positive?
      if product.display_price_kind == 'price_with_tax' && price_cents_currencies&.dig(selected_currency_code, 'price_without_tax_cents')&.positive?
        return price_cents_currencies[selected_currency_code]['price_with_tax_cents']
      end

      price_cents_currencies[selected_currency_code]['price_without_tax_cents']

    else
      product.default_display_price.bank.update_rates
      product.default_display_price.exchange_to(selected_currency_code).cents
    end
  end

  private

  def price_cents_currencies
    @price_cents_currencies ||= if product.price_cents_currencies.is_a?(Hash)
                                  product.price_cents_currencies
                                else
                                  JSON.parse(product.price_cents_currencies)
                                end
  end
end
