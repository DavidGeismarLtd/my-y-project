require 'administrate/field/base'

class PriceTiersField < Administrate::Field::Number
  def self.permitted_attribute(_attr, _options = nil)
    {
      price_tiers_attributes: %i[max min price_without_tax_cents price_with_tax_cents]
    }
  end

  def display_tiers
    tiers_info = @data.each_with_index.map do |tier, index|
      min = tier.min
      max = tier.max.nil? ? 'Unlimited' : tier.max
      price_without_tax = tier.price_without_tax_cents.nil? ? 'Not specified' : "#{tier.price_without_tax_cents / 100.0}"
      price_with_tax = tier.price_with_tax_cents.nil? ? 'Not specified' : "#{tier.price_with_tax_cents / 100.0}"

      "Tier #{index + 1}: Minimum Volume: #{min}, Maximum Volume: #{max}, Price Without Tax: $#{price_without_tax}, Price With Tax: $#{price_with_tax}"
    end

    tiers_info.join("\n")
  end
end
