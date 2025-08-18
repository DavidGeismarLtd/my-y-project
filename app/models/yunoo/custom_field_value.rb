# == Schema Information
#
# Table name: yunoo_custom_field_values
#
#  id                         :bigint           not null, primary key
#  entity_type                :string           not null
#  value                      :text
#  account_id                 :bigint           not null
#  custom_field_definition_id :bigint           not null
#  entity_id                  :bigint           not null
#
# Indexes
#
#  index_ycfd_on_ycfd_id                          (custom_field_definition_id)
#  index_ycfv_on_entity_id                        (entity_type,entity_id)
#  index_yunoo_custom_field_values_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (custom_field_definition_id => yunoo_custom_field_definitions.id)
#
module Yunoo
  class CustomFieldValue < ActiveRecord::Base
    include Tenantable
    belongs_to :custom_field_definition, class_name: 'Yunoo::CustomFieldDefinition'
    belongs_to :entity, polymorphic: true

    validate :required_value_present

    validate :value_unique_within_account_for_definition,
          if: -> { custom_field_definition&.unique? && value.present? }

    def self.table_name_prefix
      'yunoo_'
    end

    private

    # Ensure the value is unique within the account for this definition
    def value_unique_within_account_for_definition
      scope = self.class.where(
        account_id: account_id,
        custom_field_definition_id: custom_field_definition_id
      ).where.not(id: id)

      exists =
        if %w[string text].include?(custom_field_definition.field_type)
          scope.where('LOWER(value) = ?', value.downcase).exists? # case-insensitive for text
        else
          scope.where(value: value).exists?
        end

      errors.add(:value, :taken) if exists
    end

    def required_value_present
      return unless custom_field_definition&.required?

      case custom_field_definition.field_type
      when "boolean"
        # If "required" for a boolean means it MUST be checked:
        errors.add(:value, :accepted) unless ActiveModel::Type::Boolean.new.cast(value)
        # If instead you only want “a value must be submitted” (0 or 1), replace the line above with:
        # errors.add(:value, :blank) if value.nil?
      else
        errors.add(:value, :blank) if value.blank?
      end
    end
  end
end
