require 'administrate/field/base'

class PriceInEurosField < Administrate::Field::Base
  def to_s
    "€ #{data / 100}"
  end
end
