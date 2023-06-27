module MulticurrencySupport
  extend ActiveSupport::Concern

  included do
    validate :check_price_cents_currencies
  end

  def price_cents_currencies
    self[:price_cents_currencies] || default_price_cents_currencies
  end

  def default_price_cents_currencies
    # exclude the default currency from the list
    account.accounts_currencies.where.not(default: true).each_with_object({}) do |account_currency, hash|
      hash[account_currency.currency.code] = {
        price_without_tax_cents: nil,
        price_with_tax_cents: nil
      }
    end
  end

  def check_price_cents_currencies
    hash_prices = if price_cents_currencies.is_a?(Hash)
                    price_cents_currencies
                  else
                    JSON.parse(price_cents_currencies)
                  end
    unless hash_prices.is_a?(Hash)
      errors.add(:price_cents_currencies, 'must be a hash')
      return
    end
    allowed_currency_codes = account.currencies.map(&:code)
    hash_prices.each do |key, prices_options|
      unless prices_options.is_a?(Hash)
        errors.add(:price_cents_currencies, "#{key} price_option must be a hash")
        return
      end
      errors.add(:price_cents_currencies, 'has invalid currency code') unless allowed_currency_codes.include?(key)
      if prices_options.nil? || !prices_options.is_a?(Hash) || prices_options.count != 2
        errors.add(:price_cents_currencies,
                   'had invalid price options')
      end
      if prices_options.keys.sort != %w[
        price_with_tax_cents price_without_tax_cents
      ]
        errors.add(:price_cents_currencies,
                   'prices options should only include price_without_tax_cents and price_with_tax_cents')
      end
      prices_options.each do |price_type, amount|
        unless amount.nil? || (amount.is_a?(Integer) && amount > 0)
          errors.add(:price_cents_currencies,
                     "#{price_type} in #{key} invalid price value")
        end
      end
    end
  rescue JSON::ParserError => e
    errors.add(:price_cents_currencies, 'must be a hash')
  end
end
