# == Schema Information
#
# Table name: yunoo_custom_field_definitions
#
#  id          :bigint           not null, primary key
#  entity_type :string           not null
#  field_type  :string           not null
#  name        :string           not null
#  required    :boolean          default(FALSE), not null
#  unique      :boolean          default(FALSE), not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_yunoo_custom_field_definitions_on_account_id  (account_id)
#  index_yunoo_custom_field_definitions_on_required    (required)
#  index_yunoo_custom_field_definitions_on_unique      (unique)
#
module Yunoo
  class CustomFieldDefinition < ActiveRecord::Base
    include Tenantable

    validates :name, presence: true
    validates :name, uniqueness: { scope: %i[account_id entity_type] }
    validates :field_type, presence: true
    validates :entity_type, presence: true
    validates :required, inclusion: { in: [true, false] }

    enum field_type: {
      string: 'string',
      text: 'text',
      integer: 'integer',
      float: 'float',
      boolean: 'boolean',
      date: 'date',
      datetime: 'datetime',
      select: 'select'
    }, _prefix: true

    enum entity_type: {
      product: 'product',
      user: 'user',
      organization: 'organization'
    }, _prefix: true

    def self.table_name_prefix
      'yunoo_'
    end
  end
end
