module LineItemableSupport
  extend ActiveSupport::Concern

  included do
    has_many :line_items, as: :line_itemable, dependent: :destroy
    accepts_nested_attributes_for :line_items, allow_destroy: true
  end
end