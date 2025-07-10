class PriceTier
  include StoreModel::Model

  ## attributes ##
  attribute :min, :integer
  attribute :max, :integer
  attribute :price_without_tax_cents, :integer
  attribute :price_with_tax_cents, :integer

  ## validations ##
  validates :min, presence: true
  validate :price_without_tax_cents_gt_50_or_nil_or_zero
  validate :price_with_tax_cents_gt_50_or_nil_or_zero
  validate :min_is_less_than_max
  ## methods ##

  private

  def price_without_tax_cents_gt_50_or_nil_or_zero
    self.price_without_tax_cents = price_without_tax_cents.to_s.gsub(/[^\d]/, '').to_i

    return if price_without_tax_cents.nil? || price_without_tax_cents.zero?

    return if price_without_tax_cents >= 50

    errors.add(:price_without_tax_cents, 'must be greater than or equal to 0.50')
  end

  def price_with_tax_cents_gt_50_or_nil_or_zero
    self.price_with_tax_cents = price_with_tax_cents.to_s.gsub(/[^\d]/, '')&.to_i
    return if price_with_tax_cents.nil? || price_with_tax_cents.zero?

    return if price_with_tax_cents >= 50

    errors.add(:price_with_tax_cents, 'must be greater than or equal to 0.50')
  end

  def min_is_less_than_max
    return if max.nil? && min.nil?

    return unless max && min > max

    errors.add(:min, 'must be less than max')
  end
end
