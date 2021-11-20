# frozen_string_literal: true

# == Schema Information
#
# Table name: arguments
#
#  id          :bigint           not null, primary key
#  description :string
#  icon        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_arguments_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Argument < ApplicationRecord
  acts_as_tenant(:account)
  extend Mobility

  ICONS = {
    clock: 'clock',
    chat: 'chat',
    check: 'check',
    bookmark: 'bookmark'
  }.freeze
  TRANSLATABLE_ATTRIBUTES = {
    description: :string
  }
  belongs_to :account
  has_and_belongs_to_many :programs
  validates :description, presence: true
  validates :icon, presence: true
  validates :icon, inclusion: { in: ICONS.stringify_keys.keys }
  translates :description, type: :string

  enum icon: ICONS

  def present_for_translation
    "Argument - #{icon}"
  end

  def self.translatable_attributes
    TRANSLATABLE_ATTRIBUTES
  end
end
