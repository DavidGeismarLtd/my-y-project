# frozen_string_literal: true

# == Schema Information
#
# Table name: sessions
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lms_data              :jsonb            not null
#  start_date            :datetime
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  lms_id                :string
#  program_id            :bigint           not null
#
# Indexes
#
#  index_sessions_on_account_id             (account_id)
#  index_sessions_on_fully_booked           (fully_booked)
#  index_sessions_on_lms_data               (lms_data) USING gin
#  index_sessions_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_sessions_on_program_id             (program_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (program_id => programs.id)
#
class Session < ApplicationRecord
  acts_as_tenant(:account)
  include Lms::Session
  include Argumentable
  include DatetimeScopeSupport
  belongs_to :program
  belongs_to :account
  has_many :products, dependent: :destroy, as: :learning_item
  has_many :group_items, as: :item, dependent: :destroy
  has_many :groups, through: :group_items
  has_many :arguments_argumentables, as: :argumentable
  has_many :arguments, through: :arguments_argumentables
  has_many :registrations, as: :learning_item, dependent: :destroy
  # max 200 caracteres
  translates :details, type: :text
  localy_validates(
    :details,
    length: { minimum: 5, maximum: 200 },
    allow_blank: true
  )
  store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit, :name
  scope :unlimited_user, -> { where('sessions.lms_data @> ?', '{"hasUserLimit": false}') }
  scope :with_product, -> { includes(:arguments).joins(:product) }
  scope :available_seats, -> { where(fully_booked: false) }
  scope :fully_booked, -> { where(fully_booked: true) }
  scope :open_for_new_registrations, -> { future_start_date }
  delegate :image_cover, :description, :skills, to: :program

  validates :lms_id, presence: true, uniqueness: { scope: :account_id }

  def yunoo_title
    <<~YUNOO_TITLE
      Session - #{start_date.strftime('%d/%m/%Y')} \
      - #{end_date.strftime('%d/%m/%Y')} \
      - #{program.name}
    YUNOO_TITLE
  end

  def open_for_new_registrations?
    end_date.future? && (unlimited_user? || !full)
  end

  def all_group_automations
    (groups + program.groups).uniq
  end

  def lms_name
    name
  end

  def unlimited_user?
    !hasUserLimit
  end

  # upon creation of user on 360 we can directly add him to the groups he's supposed to be part of
  def group_items_params(group_items)
    hash = {}
    count = 0
    group_items.uniq.compact.each do |group_item|
      unless hash.values.include?(group_item.group._id)
        count += 1
        hash[count.to_s] = group_item.group._id
      end
    end
    hash
  end

  def categories_for_gtm
    ''
  end
end
