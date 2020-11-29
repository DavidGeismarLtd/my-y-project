# frozen_string_literal: true

class Argument < ApplicationRecord
  extend Enumerize
  ICONS = %i[clock chat check bookmark].freeze
  belongs_to :program

  validates :description, :icon, presence: true

  enumerize :icon, in: ICONS
end
