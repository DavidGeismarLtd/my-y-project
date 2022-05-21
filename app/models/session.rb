# frozen_string_literal: true

# == Schema Information
#
# Table name: sessions
#
#  id         :bigint           not null, primary key
#  full       :boolean          default(FALSE)
#  lms_data   :jsonb            not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  program_id :bigint           not null
#
# Indexes
#
#  index_sessions_on_account_id  (account_id)
#  index_sessions_on_lms_data    (lms_data) USING gin
#  index_sessions_on_program_id  (program_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (program_id => programs.id)
#
class Session < ApplicationRecord
  acts_as_tenant(:account)
  include Lms::Session
  belongs_to :program
  belongs_to :account
  has_many :arguments_argumentables, as: :argumentable
  has_many :arguments, through: :arguments_argumentables
  has_many :products, dependent: :destroy, as: :learning_item
  has_many :group_items, as: :item, dependent: :destroy
  has_many :groups, through: :group_items
  has_many :registrations, as: :learning_item, dependent: :destroy
  store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit
  scope :future_start_date, -> { where('(sessions.lms_data::jsonb->> ?) > ?', 'startDate', Time.now) }
  scope :future_end_date, -> { where('(sessions.lms_data::jsonb->> ?) > ?', 'endDate', Time.now) }
  scope :passed, -> { where('(sessions.lms_data::jsonb->> ?) < ?', 'startDate', Time.now) }
  scope :unlimited_user, -> { where('sessions.lms_data @> ?', '{"hasUserLimit": false}') }
  scope :order_by_start_date_asc, -> { order(Arel.sql("lms_data->>'startDate'").asc) }
  scope :with_product, -> { includes(:arguments).joins(:product) }
  scope :available_seats, -> { where(full: false) }
  scope :full, -> { where(full: true) }
  scope :open_for_new_registrations, -> { future_start_date }
  delegate :image_cover, :description, :skills, to: :program

  def yunoo_title
    <<~YUNOO_TITLE
      Session - #{Date.parse(startDate).strftime('%d/%m/%Y')} \
      - #{Date.parse(endDate).strftime('%d/%m/%Y')} \
      - #{program.name}
    YUNOO_TITLE
  end

  def open_for_new_registrations?
    future_end_date? && (unlimited_user? || !full?)
  end

  def all_group_automations
    (groups + program.groups).uniq
  end

  def future_end_date?
    Date.today < Date.parse(endDate)
  end

  def unlimited_user?
    !hasUserLimit
  end

  def full?
    session_users = account.lms_client.retrieve_program_session_users(_id)
    real_time_userLimit = get_from_360.userLimit
    return false unless real_time_userLimit

    session_users.count > real_time_userLimit
  end

  def available_seats?
    !full?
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
