# This service is used to fetch the display price of a product
# in a specific currency, either price_without_tax or price_with_tax
# Always returns a hash with price_cents and currency_code for consistency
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
    # Handle tiered pricing products
    if product.tiered_pricing?
      result = handle_tiered_pricing
      return result
    end

    # Handle regular pricing products
    handle_regular_pricing
  end

  private

  def handle_tiered_pricing
    right_tier = product.tier_for_quantity(quantity)

    if right_tier.nil?
      # Fall back to default pricing if no tier is found
      return handle_regular_pricing
    end

    price_cents = determine_tier_price(right_tier)

    # Handle currency conversion for tiered pricing
    handle_tiered_currency_conversion(price_cents)
  end

  def determine_tier_price(tier)
    if product.display_price_kind == 'price_with_tax' && tier.price_with_tax_cents&.positive?
      tier.price_with_tax_cents
    else
      tier.price_without_tax_cents
    end
  end

  def handle_tiered_currency_conversion(price_cents)
    # Use default currency if selected currency matches default
    if selected_currency_code == default_currency_code
      return { price_cents: price_cents, currency_code: default_currency_code }
    end

    # For tiered pricing, we need to convert from the default currency to the selected currency
    # since tier prices are stored in the default currency
    begin
      # Create a Money object in the default currency
      default_money = Money.from_cents(price_cents, default_currency_code)

      # Update exchange rates to ensure we have the latest rates
      default_money.bank.update_rates

      # Convert to the selected currency
      converted_money = default_money.exchange_to(selected_currency_code)
      { price_cents: converted_money.cents, currency_code: selected_currency_code }
    rescue CurrencyUnavailable, Money::Currency::UnknownCurrency
      # Fall back to default currency if conversion fails
      { price_cents: price_cents, currency_code: default_currency_code }
    end
  end

  def handle_regular_pricing
    # Use default currency if selected currency matches default
    if selected_currency_code == default_currency_code
      return { price_cents: product.default_display_price_cents, currency_code: default_currency_code }
    end

    # Try to use specific currency pricing if available
    if price_currency&.price_without_tax_cents&.positive?
      price_cents = determine_currency_price(price_currency)
      return { price_cents: price_cents, currency_code: selected_currency_code }
    end

    # Fall back to currency conversion
    handle_currency_conversion
  end

  def determine_currency_price(price_currency)
    if product.display_price_kind == 'price_with_tax' && price_currency.price_with_tax_cents&.positive?
      price_currency.price_with_tax_cents
    else
      price_currency.price_without_tax_cents
    end
  end

  def handle_currency_conversion
    # Update exchange rates to ensure we have the latest rates
    # This is not ideal for performance but ensures accuracy
    product.default_display_price.bank.update_rates

    begin
      converted_price = product.default_display_price.exchange_to(selected_currency_code)
      { price_cents: converted_price.cents, currency_code: selected_currency_code }
    rescue CurrencyUnavailable, Money::Currency::UnknownCurrency
      # Fall back to default currency if conversion fails
      { price_cents: product.default_display_price_cents, currency_code: default_currency_code }
    end
  end

  def price_currency
    @price_currency ||= product.price_cents_currencies.find do |price_currency|
      price_currency.currency == selected_currency_code
    end
  end
end
