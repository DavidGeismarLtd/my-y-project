require 'administrate/field/base'

class CustomFieldField < Administrate::Field::Base
  def self.permitted_attribute(_attr, _options = nil)
    {
      custom_field_values_attributes: %i[custom_field_definition_id value _destroy]
    }
  end

  def to_s
    data
  end
end
