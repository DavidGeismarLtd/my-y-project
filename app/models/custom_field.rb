# == Schema Information
#
# Table name: custom_fields
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  account_id :bigint
#
# Indexes
#
#  index_custom_fields_on_account_id  (account_id)
#
class CustomField < ApplicationRecord
  include Lms::CustomField
  acts_as_tenant(:account)
end
