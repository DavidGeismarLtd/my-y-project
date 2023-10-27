# == Schema Information
#
# Table name: rise_up_modules
#
#  id                  :bigint           not null, primary key
#  duration_in_hours   :integer          default(0)
#  duration_in_minutes :integer          default(0)
#  lifecycle           :string           default("live")
#  lms_data            :jsonb            not null
#  lms_name            :string
#  position            :integer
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
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include LearningItemSupport
    include Lms::RiseUp::Module
    include Lms::ModuleSupport
    belongs_to :training, foreign_key: 'rise_up_training_id', class_name: 'RiseUp::Training'
    default_scope { order(position: :asc) }
    # include SessionableSupport
  end
end
