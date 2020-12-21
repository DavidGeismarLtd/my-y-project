# frozen_string_literal: true

class Argument < ApplicationRecord
  ICONS = {
    clock: 'clock',
    chat: 'chat',
    check: 'check',
    bookmark: 'bookmark'
  }.freeze
  has_and_belongs_to_many :programs
  validates :description, presence: true
  validates :icon, presence: true
  validates :icon, inclusion: { in: ICONS.stringify_keys.keys }

  enum icon: ICONS
end
