# frozen_string_literal: true

# == Schema Information
#
# Table name: three_sixty_learning_sessions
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
#  program_id            :bigint           not null
#
# Indexes
#
#  index_three_sixty_learning_sessions_on_account_id             (account_id)
#  index_three_sixty_learning_sessions_on_fully_booked           (fully_booked)
#  index_three_sixty_learning_sessions_on_lms_data               (lms_data) USING gin
#  index_three_sixty_learning_sessions_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_three_sixty_learning_sessions_on_program_id             (program_id)
#  index_tsl_sessions_on_slug_and_account_id                     (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (program_id => three_sixty_learning_programs.id)
#  fk_rails_...  (program_id => three_sixty_learning_programs.id)
#
module ThreeSixtyLearning
  class Session < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::ThreeSixtyLearning::Session
    include SessionSupport
    store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit, :name, :sessionName, :sessionId

    belongs_to :program, optional: true
    has_many :three_sixty_learning_products_sessions, class_name: 'ThreeSixtyLearning::ProductsSession',
                                                      dependent: :destroy

    def sessionable
      program
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
