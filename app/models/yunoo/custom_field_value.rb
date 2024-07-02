module Yunoo
  class CustomFieldValue < ActiveRecord::Base
    include Tenantable
    belongs_to :custom_field_definition, class_name: 'Yunoo::CustomFieldDefinition',
                                         foreign_key: 'yunoo_custom_field_definiton_id'
    belongs_to :entity, polymorphic: true
  end
end
