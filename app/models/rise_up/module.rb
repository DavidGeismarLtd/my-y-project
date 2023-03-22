# == Schema Information
#
# Table name: rise_up_modules
#
#  id                  :bigint           not null, primary key
#  lms_data            :jsonb            not null
#  lms_name            :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  lms_id              :string           not null
#  rise_up_training_id :bigint           not null
#
# Indexes
#
#  index_rise_up_modules_on_account_id             (account_id)
#  index_rise_up_modules_on_lms_data               (lms_data) USING gin
#  index_rise_up_modules_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_modules_on_rise_up_training_id    (rise_up_training_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (rise_up_training_id => rise_up_trainings.id)
#
module RiseUp
  class Module < ApplicationRecord
    include LearningItemSupport
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::Module
    include Tenantable
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    belongs_to :training, foreign_key: 'rise_up_training_id', class_name: 'RiseUp::Training'
    translates :yunoo_title, type: :string
    # include SessionableSupport
  end
end
