module CustomFieldSupport
  extend ActiveSupport::Concern
  included do
    has_many :custom_field_values, as: :entity, class_name: 'Yunoo::CustomFieldValue', dependent: :destroy
    has_many :custom_field_definitions, through: :custom_field_values, class_name: 'Yunoo::CustomFieldDefinition'
    accepts_nested_attributes_for :custom_field_values, allow_destroy: true
  end
end
