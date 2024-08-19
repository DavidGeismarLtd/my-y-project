# == Schema Information
#
# Table name: yunoo_custom_field_definitions
#
#  id          :bigint           not null, primary key
#  entity_type :string           not null
#  field_type  :string           not null
#  name        :string           not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_yunoo_custom_field_definitions_on_account_id  (account_id)
#
module Yunoo
  class CustomFieldDefinition < ActiveRecord::Base
    include Tenantable
    enum field_type: %i[string text integer float boolean date datetime], _prefix: true
    enum entity_type: %i[product user], _prefix: true

    def self.table_name_prefix
      'yunoo_'
    end
  end
end
