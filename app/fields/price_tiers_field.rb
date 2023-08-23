require 'administrate/field/base'

class PriceTiersField < Administrate::Field::Number
  def self.permitted_attribute(_attr, _options = nil)
    {
      price_tiers_attributes: %i[max min price_without_tax_cents price_with_tax_cents]
    }
  end
end
