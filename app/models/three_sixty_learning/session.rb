# frozen_string_literal: true

# == Schema Information
#
# Table name: three_sixty_learning_sessions
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lms_data              :jsonb            not null
#  lms_name              :string
#  start_date            :datetime
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  lms_id                :string
#  program_id            :bigint           not null
#
# Indexes
#
#  index_three_sixty_learning_sessions_on_account_id             (account_id)
#  index_three_sixty_learning_sessions_on_fully_booked           (fully_booked)
#  index_three_sixty_learning_sessions_on_lms_data               (lms_data) USING gin
#  index_three_sixty_learning_sessions_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_three_sixty_learning_sessions_on_program_id             (program_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (program_id => three_sixty_learning_programs.id)
#
module ThreeSixtyLearning
  class Session < ApplicationRecord
    include Lms::ThreeSixtyLearning::Session
    include SessionSupport
    belongs_to :program
    scope :available_seats, -> { where(fully_booked: false) }
    scope :fully_booked, -> { where(fully_booked: true) }
  end
end
