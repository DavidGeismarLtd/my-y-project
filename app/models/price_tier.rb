class PriceTier
  include StoreModel::Model

  ## attributes ##
  attribute :currency, :string
  attribute :min, :integer
  attribute :max, :integer
  attribute :price_without_tax_cents, :integer
  attribute :price_with_tax_cents, :integer

  ## validations ##
  validates :min, presence: true
  validates :price_without_tax_cents, numericality: { greater_than: 50 }
  validates :price_with_tax_cents, numericality: { greater_than: 50 }, allow_nil: true
  validate :min_is_less_than_max
  validate :currency_exists
  ## methods ##

  private

  def min_is_less_than_max
    return unless max && min > max

    errors.add(:min, 'must be less than max')
  end

  def allowed_currency_codes
    parent.account.currencies.map(&:code)
  end

  def currency_exists
    return unless parent

    errors.add(:currency, :invalid_currency_code) unless allowed_currency_codes.include?(currency)
  end
end
