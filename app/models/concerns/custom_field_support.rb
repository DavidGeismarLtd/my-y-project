module CustomFieldSupport
  extend ActiveSupport::Concern
  included do
    has_many :custom_field_values, as: :entity, class_name: 'Yunoo::CustomFieldValue', dependent: :destroy
    has_many :custom_field_definitions, through: :custom_field_values, class_name: 'Yunoo::CustomFieldDefinition'
    accepts_nested_attributes_for :custom_field_values, allow_destroy: true


    scope :with_custom_field, lambda { |name:, value:|
      joins(:custom_field_values)
        .joins("INNER JOIN yunoo_custom_field_definitions ON yunoo_custom_field_definitions.id = yunoo_custom_field_values.custom_field_definition_id")
        .where(
          yunoo_custom_field_definitions: { name: name, entity_type: name.demodulize.underscore },
          yunoo_custom_field_values: { value: value }
        )
    }
  end

  def set_custom_field(name, value)
    definition = Yunoo::CustomFieldDefinition.find_by!(
      name: name,
      entity_type: self.class.name.demodulize.underscore,
      account_id: self.account_id
    )

    cfv = custom_field_values.find_or_initialize_by(custom_field_definition: definition)
    cfv.value = value
    cfv.save!
  end
end
