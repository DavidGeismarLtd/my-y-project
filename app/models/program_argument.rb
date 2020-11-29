# frozen_string_literal: true

class ProgramArgument < ApplicationRecord
  ICONS = {
    clock: 'clock',
    chat: 'chat',
    check: 'check',
    bookmark: 'bookmark'
  }.freeze
  belongs_to :program

  validates :description, presence: true
  validates :icon, presence: true
  validates :icon, inclusion: { in: ICONS.stringify_keys.keys }

  enum icon: ICONS
end
