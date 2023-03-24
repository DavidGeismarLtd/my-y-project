# == Schema Information
#
# Table name: rise_up_sessions
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lms_data              :jsonb            not null
#  start_date            :datetime
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  lms_id                :string           not null
#  rise_up_training_id   :bigint           not null
#
# Indexes
#
#  index_rise_up_sessions_on_account_id             (account_id)
#  index_rise_up_sessions_on_lms_data               (lms_data) USING gin
#  index_rise_up_sessions_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_sessions_on_rise_up_training_id    (rise_up_training_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (rise_up_training_id => rise_up_trainings.id)
#
module RiseUp
  class Session < ApplicationRecord
    include LearningItemSupport
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::Session
    include SessionSupport
    store_accessor :lms_data, :seats
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    belongs_to :training, foreign_key: 'rise_up_training_id', class_name: 'RiseUp::Training'
    has_many :sessions_session_groups, class_name: 'RiseUp::SessionsSessionGroup', dependent: :destroy,
                                       foreign_key: 'rise_up_session_id'
    has_many :session_groups, through: :sessions_session_groups, class_name: 'RiseUp::SessionGroup',
                              source: :session_group
    # include SessionableSupport

    def lms_name
      training.title
    end
  end
end
