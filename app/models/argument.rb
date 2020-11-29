# frozen_string_literal: true

class Argument < ApplicationRecord
  extend Enumerize
  ICONS = {
    clock: 'clock',
    chat: 'chat',
    check: 'check',
    bookmark: 'bookmark',
  }.freeze
  belongs_to :program

  validates :description, presence: true
  validates :icon, presence: true
  validates :icon, inclusion: { in: ICONS.stringify_keys.keys }

  enumerize :icon, in: ICONS
end
