# frozen_string_literal: true

require 'administrate/field/base'

class PriceCurrenciesField < Administrate::Field::HasMany
  def self.permitted_attribute(_attr, _options = {})
    {
      price_cents_currencies_attributes: %i[currency price_without_tax_cents price_with_tax_cents]
    }
  end
end
