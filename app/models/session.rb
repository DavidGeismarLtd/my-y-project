# frozen_string_literal: true

class Session < ApplicationRecord
  include Lms::Session
  belongs_to :program
  has_many :registrations
end
