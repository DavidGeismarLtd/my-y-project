class Utilities
  def self.shop_currency_symbol
    Money::Currency.find(
      ActsAsTenant.current_tenant.default_currency_code
    ).symbol
  end
end
