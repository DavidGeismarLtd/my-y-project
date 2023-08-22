class PriceTier
  include StoreModel::Model

  ## attributes ##
  attribute :min, :integer
  attribute :max, :integer
  attribute :price_without_tax_cents, :integer
  attribute :price_with_tax_cents, :integer

  ## validations ##
  validates :min, presence: true
  validates :price_without_tax_cents, numericality: { greater_than: 50 }
  validates :price_with_tax_cents, numericality: { greater_than: 50 }, allow_nil: true
  validate :min_is_less_than_max
  ## methods ##

  private

  def min_is_less_than_max
    return unless max && min > max

    errors.add(:min, 'must be less than max')
  end
end
