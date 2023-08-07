module MulticurrencySupport
  extend ActiveSupport::Concern

  included do
    include StoreModel::NestedAttributes

    attribute :price_cents_currencies, ProductPrice.to_array_type
    validates :price_cents_currencies, store_model: true

    accepts_nested_attributes_for :price_cents_currencies
  end

  def price_cents_currencies
    super.presence || default_price_cents_currencies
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
