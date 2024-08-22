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

    def self.table_name_prefix
      'yunoo_'
    end
  end
end
