# == Schema Information
#
# Table name: rise_up_groups
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  lms_name   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string           not null
#
# Indexes
#
#  index_rise_up_groups_on_account_id             (account_id)
#  index_rise_up_groups_on_lms_data               (lms_data) USING gin
#  index_rise_up_groups_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module RiseUp
  class Group < ApplicationRecord
    include LearningItemSupport
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::Group
    include Tenantable
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    has_many :sessions_session_groups, class_name: 'RiseUp::SessionsSessionGroup', dependent: :destroy
    has_many :sessions, through: :sessions_session_groups, class_name: 'RiseUp::Session'
    # include SessionableSupport
  end
end
