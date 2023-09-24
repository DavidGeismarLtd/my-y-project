# == Schema Information
#
# Table name: rise_up_trainings
#
#  id          :bigint           not null, primary key
#  lifecycle   :string           default("live")
#  lms_data    :jsonb            not null
#  lms_name    :string
#  yunoo_title :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#  lms_id      :string           not null
#
# Indexes
#
#  index_rise_up_trainings_on_account_id             (account_id)
#  index_rise_up_trainings_on_lms_data               (lms_data) USING gin
#  index_rise_up_trainings_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module RiseUp
  class Training < ApplicationRecord
    include LearningItemSupport
    SESSION_CLASS = 'RiseUp::Session'
    SESSION_FOREIGN_KEY = 'rise_up_training_id'
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::Training
    include SessionableSupport
    store_accessor :lms_data, :title, :banner, :img
    has_many :session_groups, class_name: 'RiseUp::SessionGroup', dependent: :destroy,
                              foreign_key: 'rise_up_training_id'
    has_many :modules, class_name: 'RiseUp::Module', dependent: :destroy, foreign_key: 'rise_up_training_id'

    def short_yunoo_title
      <<~SHORT_YUNOO_TITLE
        #{I18n.t('activerecord.models.rise_up/training.one')} \
        - #{lms_name.truncate(50)}
      SHORT_YUNOO_TITLE
    end
    # include SessionableSupport
  end
end
