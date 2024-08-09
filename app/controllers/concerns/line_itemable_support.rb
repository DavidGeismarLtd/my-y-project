module LineItemableSupport
  extend ActiveSupport::Concern

  included do
    has_many :line_items, as: :line_itemable, dependent: :destroy
    accepts_nested_attributes_for :line_items, allow_destroy: true
  end

  def compute_totals!
    line_items.each(&:compute_total!)
    total = line_items.sum(&:total_without_tax_cents)
    self.total_without_tax_cents = total
    self.total_with_tax_cents = total
    self.total_with_tax_and_discount_cents = total
    self.total_tax_cents = 0
    self.total_discount_cents = 0
  end
end
