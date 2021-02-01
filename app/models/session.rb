# frozen_string_literal: true

class Session < ApplicationRecord
  include Lms::Session
  belongs_to :program
  has_many :registrations
  store_accessor :lms_data, :_id, :startDate, :endDate
  scope :future, -> { where('(lms_data::jsonb->> ?) > ?', 'startDate', Time.now) }
  scope :passed, -> { where('(lms_data::jsonb->> ?) < ?', 'startDate', Time.now) }
end
