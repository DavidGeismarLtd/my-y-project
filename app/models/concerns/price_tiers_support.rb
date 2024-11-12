module PriceTiersSupport
  extend ActiveSupport::Concern
  included do
    include StoreModel::NestedAttributes

    attribute :price_tiers, PriceTier.to_array_type
    validates :price_tiers, store_model: true, allow_blank: true
    validate :price_tiers_in_different_ranges

    accepts_nested_attributes_for :price_tiers, reject_if: :all_blank, allow_destroy: true
    before_save do
      reset_stripe_prices if acquisition_mode_tiered?
    end

    before_validation do
      # this is most probably a bad solution but I dont know how to do it better
      self.price_tiers = nil if untouched_default_price_tiers?
    end
  end

  def reset_stripe_prices
    self.stripe_test_price_id = nil
    self.stripe_live_price_id = nil
  end

  def price_tiers
    super.presence || default_price_tiers
  end

  def ordered_price_tiers
    price_tiers.sort_by { |tier| [tier.min, tier.max || Float::INFINITY] }
  end

  def tier_for_quantity(quantity)
    ordered_price_tiers.find do |tier|
      quantity.to_i >= tier.min && (tier.max.nil? || quantity.to_i <= tier.max)
    end
  end

  def price_tiers_supported?
    account&.payment_processor_stripe?
  end

  private

  def untouched_default_price_tiers?
    price_tiers.count == 1 &&
      price_tiers.first.min == 1 &&
      price_tiers.first.max.blank? &&
      (price_tiers.first.price_without_tax_cents.blank? || price_tiers.first.price_without_tax_cents.zero?) &&
      (price_tiers.first.price_with_tax_cents.blank? || price_tiers.first.price_with_tax_cents.zero?)
  end

  def default_price_tiers
    [
      PriceTier.new(
        parent: self,
        min: 1,
        max: nil,
        price_without_tax_cents: nil,
        price_with_tax_cents: nil
      )

    ]
  end

  def price_tiers_in_different_ranges
    return unless self[:price_tiers].present?

    sorted_tiers = ordered_price_tiers

    sorted_tiers.each_cons(2) do |first_tier, second_tier|
      if first_tier.max.nil? || first_tier.max + 1 != second_tier.min
        errors.add(:price_tiers, 'have gaps or overlaps in the range')
        break
      end
    end
  end
end
