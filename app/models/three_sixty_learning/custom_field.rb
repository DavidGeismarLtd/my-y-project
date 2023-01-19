# == Schema Information
#
# Table name: custom_fields
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  name       :string
#  account_id :bigint
#  lms_id     :string
#
# Indexes
#
#  index_custom_fields_on_account_id             (account_id)
#  index_custom_fields_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_custom_fields_on_name_and_account_id    (name,account_id) UNIQUE
#
module ThreeSixtyLearning
  class CustomField < ApplicationRecord
    include Lms::ThreeSixtyLearning::CustomField
    include Tenantable

    self.table_name = 'custom_fields'
  end
end
