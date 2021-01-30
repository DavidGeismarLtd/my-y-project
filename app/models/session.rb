# frozen_string_literal: true

class Session < ApplicationRecord
  include Lms::Session
  belongs_to :program
  has_many :registrations
  store_accessor :lms_data, :_id
  validates :start_date_time, :end_date_time, presence: true

  def end_date_time_passed?
    DateTime.now > end_date_time
  end

  def start_date_time_passed?
    DateTime.now > start_date_time
  end
end
