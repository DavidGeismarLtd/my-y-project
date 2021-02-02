# frozen_string_literal: true

class Session < ApplicationRecord
  include Lms::Session
  belongs_to :program
  has_many :registrations
  store_accessor :lms_data, :_id, :startDate, :endDate
  scope :future, -> { where('(lms_data::jsonb->> ?) > ?', 'startDate', Time.now) }
  scope :passed, -> { where('(lms_data::jsonb->> ?) < ?', 'startDate', Time.now) }

  def self.default_duration(program)
    program.dpc? ? 1.month : 6.months
  end

  class << self
    def create_with_360(program:, start_date:, end_date:)
      response = LMS_CLIENT.create_session(
        program.lms_data['_id'],
        {
          startDate: start_date.iso8601,
          endDate: end_date.iso8601,
          'tutors[]' => [program.author.email]
        }
      )
      if response['status'] == 'session_created'
        create(
          program: program,
          lms_data: LMS_CLIENT.get_session(response['_id'])
        )
      else
        Sentry.capture_message(response['error'])
      end
    end
  end
end
