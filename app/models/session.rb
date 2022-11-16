# frozen_string_literal: true

# == Schema Information
#
# Table name: sessions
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
#  lms_id                :string
#  program_id            :bigint           not null
#
# Indexes
#
#  index_sessions_on_account_id             (account_id)
#  index_sessions_on_fully_booked           (fully_booked)
#  index_sessions_on_lms_data               (lms_data) USING gin
#  index_sessions_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_sessions_on_program_id             (program_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (program_id => programs.id)
#
class Session < ApplicationRecord
  include Lms::Session
  include SessionSupport
  belongs_to :program
  scope :unlimited_user, -> { where('sessions.lms_data @> ?', '{"hasUserLimit": false}') }
  scope :available_seats, -> { where(fully_booked: false) }
  scope :fully_booked, -> { where(fully_booked: true) }
  scope :open_for_new_registrations, -> { future_start_date }
  delegate :image_cover, :description, :skills, to: :program

  def yunoo_title
    <<~YUNOO_TITLE
      Session - #{start_date.strftime('%d/%m/%Y')} \
      - #{end_date.strftime('%d/%m/%Y')} \
      - #{program.name}
    YUNOO_TITLE
  end

  def open_for_new_registrations?
    end_date.future? && (unlimited_user? || !full)
  end

  def lms_name
    name
  end

  def unlimited_user?
    !hasUserLimit
  end

  end
end
