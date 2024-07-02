module Yunoo
  class CustomFieldDefinition < ActiveRecord::Base
    include Tenantable
    enum field_type: %i[string text integer float boolean date datetime], _prefix: true
    enum entity_type: %i[product], _prefix: true
  end
end
