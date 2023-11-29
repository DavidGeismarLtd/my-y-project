require "administrate/field/base"

class LineItemField < Administrate::Field::Base
  def self.permitted_attribute(_attr, _options = nil)
    {
      line_items_attributes: %i[product_id quantity _destroy]
    }
  end

  def to_s
    data
  end

  def candidates
    Product.all
  end
end
