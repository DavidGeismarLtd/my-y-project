# == Schema Information
#
# Table name: rise_up_session_groups
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE), not null
#  lifecycle             :string           default("live")
#  lms_data              :jsonb            not null
#  lms_name              :string
#  slug                  :string
#  start_date            :datetime
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  lms_id                :string           not null
#  rise_up_training_id   :bigint           not null
#
# Indexes
#
#  index_rise_up_session_groups_on_account_id             (account_id)
#  index_rise_up_session_groups_on_lms_data               (lms_data) USING gin
#  index_rise_up_session_groups_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_session_groups_on_rise_up_training_id    (rise_up_training_id)
#  index_rise_up_session_groups_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (rise_up_training_id => rise_up_trainings.id)
#
module RiseUp
  class SessionGroup < ApplicationRecord
    include Lms::LearningItemSupport
    include SessionSupport
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::SessionGroup
    store_accessor :lms_data, :seats
    belongs_to :training, foreign_key: 'rise_up_training_id', class_name: 'RiseUp::Training'
    has_many :products_session_groups, foreign_key: 'rise_up_session_group_id'
    has_many :products, through: :products_session_groups, source: :session_group
    has_many :sessions_session_groups, class_name: 'RiseUp::SessionsSessionGroup', dependent: :destroy,
                                       foreign_key: 'rise_up_session_group_id'
    has_many :sessions, class_name: 'RiseUp::Session', through: :sessions_session_groups, source: :session

    def sessionable
      training
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
