module MulticurrencySupport
  extend ActiveSupport::Concern

  included do
    include StoreModel::NestedAttributes

    attribute :price_cents_currencies, ProductPrice.to_array_type
    validates :price_cents_currencies, store_model: true, if: -> { account.multicurrency? }, allow_blank: true

    accepts_nested_attributes_for :price_cents_currencies
  end

  def price_cents_currencies
    if defined?(super)
      super.presence || default_price_cents_currencies
    else
      default_price_cents_currencies
    end
  end

  def alternate_currencies
    account.accounts_currencies.includes(:currency).where(default: false).map(&:currency)
  end

  def alternate_currency_codes
    alternate_currencies.pluck(:code)
  end

  def default_price_cents_currencies
    account.alternate_currencies_codes.map do |currency_code|
      ProductPrice.new(
        parent: self,
        currency: currency_code,
        price_without_tax_cents: nil,
        price_with_tax_cents: nil
      )
    end
  end
end
