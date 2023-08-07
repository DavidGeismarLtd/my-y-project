# frozen_string_literal: true

require 'administrate/field/base'

class PriceCurrenciesField < Administrate::Field::Number
  def self.permitted_attribute(_attr, _options = nil)
    { price_cents_currencies_attributes: {} }

    # { price_cents_currencies: { 'USD' => [:price_without_tax_cents, :price_with_tax_cents], ... } }
    # account.currencies
    # {
    #   usd: { price_without_tax_cents: , price_with_tax_cents: },
    #   gbp: { }
    # }
    # ActsAsTenant.current_tenant.alternate_currencies.map(&:code).each_with_object([:type]) do |currency_code, arr|
    #   arr << {
    #     currency_code => %i[
    #       price_without_tax_cents
    #       price_with_tax_cents
    #     ]
    #   }
    # end
  end
end
