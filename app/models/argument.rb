# frozen_string_literal: true

class Argument < ApplicationRecord
  extend Enumerize
  ICONS = %i[clock chat check bookmark].freeze
  belongs_to :program

  validates :description, presence: true
  validates :icon, presence: true
  validates :icon, inclusion: { in: ICONS.stringify_keys.keys }

  enumerize :icon, in: ICONS
end
