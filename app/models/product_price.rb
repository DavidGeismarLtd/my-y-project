class ProductPrice
  include StoreModel::Model

  ## attributes ##
  attribute :currency, :string
  attribute :price_without_tax_cents, :integer
  attribute :price_with_tax_cents, :integer

  ## validations ##
  validates :currency, presence: true
  validates :price_without_tax_cents, numericality: { greater_than: 50 }, allow_nil: true
  validates :price_with_tax_cents, numericality: { greater_than: 50 }, allow_nil: true
  validate :currency_exists

  ## methods ##
  def price_without_tax_cents
    super&.zero? ? nil : super
  end

  def price_with_tax_cents
    super&.zero? ? nil : super
  end

  private

  def allowed_currency_codes
    parent.account.currencies.map(&:code)
  end

  def currency_exists
    return unless parent

    errors.add(:currency, :invalid_currency_code) unless allowed_currency_codes.include?(currency)
  end
end
