# frozen_string_literal: true

# == Schema Information
#
# Table name: programs
#
#  id                               :bigint           not null, primary key
#  best_seller_tag                  :boolean
#  default_lms_image                :jsonb            not null
#  description                      :text
#  duration_in_hours                :integer          default(0)
#  duration_in_minutes              :integer          default(0)
#  lms_data                         :jsonb            not null
#  lms_title                        :string
#  only_show_in_available_languages :boolean          default(FALSE)
#  order                            :integer
#  publication_status               :string           default("draft")
#  session_subscription_mode        :string           default("unique")
#  upcoming_date                    :date
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  account_id                       :bigint           not null
#  author_id                        :bigint
#  lms_id                           :string
#
# Indexes
#
#  index_programs_on_account_id             (account_id)
#  index_programs_on_author_id              (author_id)
#  index_programs_on_lms_data               (lms_data) USING gin
#  index_programs_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (author_id => authors.id)
#
class Program < ApplicationRecord
  include ProgramSupport::ProductSupport
  include ProgramSupport::AdminPresenters
  include ProgramSupport::SessionSupport
  include ProgramSupport::ProgramStatusSupport
  include Lms::Program
  include SkillsSupport

  acts_as_tenant(:account)
  store_accessor :lms_data, :name, :elements, :_id
  belongs_to :author, optional: true
  belongs_to :account
  has_many :products, as: :learning_item, dependent: :destroy
  has_many :group_items, as: :item, dependent: :destroy
  has_many :groups, through: :group_items
  has_many :tickets, dependent: :nullify
  has_many :sessions, dependent: :destroy
  has_many :registrations, through: :sessions
  has_many :courses_programs, dependent: :destroy
  has_many :courses, through: :courses_programs

  has_many :sessions_with_future_start_date, lambda {
    future_start_date.includes(%i[program arguments])
  }, class_name: 'Session'
  has_many :session_with_earliest_future_start_date, lambda {
    future_start_date.order("lms_data ->'startDate' ASC".arel_sql)
  }, class_name: 'Session'
  has_many :session_with_earliest_future_end_date, lambda {
    future_end_date.order("lms_data ->'endDate' ASC".arel_sql)
  }, class_name: 'Session'
  has_many :future_end_date_session_ordered_by_price_asc, lambda {
                                                            future_end_date.with_product_by_price_asc
                                                          }, class_name: 'Session'
  has_many :sessions_with_future_end_date, lambda {
    future_end_date.includes(%i[program arguments])
  }, class_name: 'Session'
  enum session_subscription_mode: { unique: 'unique', selectable: 'selectable' },
       _prefix: :session_subscription_mode

  validates_numericality_of :duration_in_hours, greater_than_or_equal_to: 0, allow_blank: true
  validates_numericality_of :duration_in_minutes, greater_than_or_equal_to: 0, less_than_or_equal_to: 60,
                                                  alow_blank: true
  validates :lms_id, presence: true, uniqueness: { scope: :account_id }

  def visible_courses
    Course.joins(:courses_programs)
          .where(
            courses_programs: {
              visible: true,
              program_id: id
            }
          ).distinct
  end

  def fully_booked_on_lms?
    false
  end

  def yunoo_title
    lms_title
  end

  def categories_for_gtm
    visible_learning_items_skills.map do |program_skill|
      program_skill.skill.yunoo_name
    end.join(', ')
  end
end
