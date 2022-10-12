class Utilities
  def self.shop_currency_code
    MoneyRails.default_currency
  end

  def self.shop_currency_symbol
    Money::Currency.find(shop_currency_code).symbol
  end
end
