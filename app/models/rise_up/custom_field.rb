# == Schema Information
#
# Table name: rise_up_custom_fields
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string           not null
#
# Indexes
#
#  index_custom_fields_on_lms_name_and_account_id        (lms_name,account_id) UNIQUE
#  index_rise_up_custom_fields_on_account_id             (account_id)
#  index_rise_up_custom_fields_on_lms_data               (lms_data) USING gin
#  index_rise_up_custom_fields_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module RiseUp
  class CustomField < ApplicationRecord
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::BaseObjectSupport
    include Lms::RiseUp::CustomField

    validates :lms_name, uniqueness: { scope: :account_id }

    # include SessionableSupport
  end
end
