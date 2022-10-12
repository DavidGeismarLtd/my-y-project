class Utilities
  def self.shop_currency_code
    ActsAsTenant.current_tenant&.shop&.currency || 'EUR'
  end

  def self.shop_currency_symbol
    Money::Currency.find(shop_currency_code).symbol
  end
end
