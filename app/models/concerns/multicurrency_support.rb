module MulticurrencySupport
  extend ActiveSupport::Concern

  included do
    attribute :price_cents_currencies, ProductPrice.to_array_type
    validates :price_cents_currencies, store_model: true
    # doesnt work
    # accepts_nested_attributes_for :price_cents_currencies
  end

  def price_cents_currencies
    super.presence || default_price_cents_currencies
  end

  def price_cents_currencies_attributes=(attributes)
    # Convert the attributes hash into an array of hashes, discarding the index keys
    price_cents_currencies_array = attributes.values.map do |price_attributes|
      {
        currency: price_attributes['currency'],
        price_without_tax_cents: price_attributes['price_without_tax_cents'].to_i,
        price_with_tax_cents: price_attributes['price_with_tax_cents'].to_i
      }
    end
    # Assign the array to the price_cents_currencies attribute
    self.price_cents_currencies = price_cents_currencies_array
  end

  def default_price_cents_currencies
    account.accounts_currencies.where.not(default: true).map do |account_currency|
      ProductPrice.new(
        parent: self,
        currency: account_currency.currency.code,
        price_without_tax_cents: nil,
        price_with_tax_cents: nil
      )
    end
  end
end
