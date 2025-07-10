# == Schema Information
#
# Table name: rise_up_sessions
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
#  index_rise_up_sessions_on_account_id             (account_id)
#  index_rise_up_sessions_on_lms_data               (lms_data) USING gin
#  index_rise_up_sessions_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_sessions_on_rise_up_training_id    (rise_up_training_id)
#  index_rise_up_sessions_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (rise_up_training_id => rise_up_trainings.id)
#
module RiseUp
  class Session < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::RiseUp::Session
    include SessionSupport
    store_accessor :lms_data, :seats, :location, :room
    belongs_to :training, foreign_key: 'rise_up_training_id', class_name: 'RiseUp::Training'
    has_many :sessions_session_groups, class_name: 'RiseUp::SessionsSessionGroup', dependent: :destroy,
                                       foreign_key: 'rise_up_session_id'
    has_many :session_groups, through: :sessions_session_groups, class_name: 'RiseUp::SessionGroup',
                              source: :session_group
    # alias training sessionable

    def sessionable
      training
    end

    def build_lms_name
      "#{training.lms_name} - #{start_date&.strftime('%d/%m/%Y')} - #{end_date&.strftime('%d/%m/%Y')} - #{location} - room #{room}"
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
