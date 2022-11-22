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
#  lms_name                         :string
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
  BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
  SESSION_CLASS = 'Session'
  include ProgramSupport::ProductSupport
  include ProgramSupport::ProgramStatusSupport
  include Lms::Program
  include SessionableSupport
  store_accessor :lms_data, :name, :elements, :_id
  has_many :sessions, dependent: :destroy
  has_many :registrations, through: :sessions
  has_many :courses_programs, dependent: :destroy
  has_many :courses, through: :courses_programs
  validates_numericality_of :duration_in_hours, greater_than_or_equal_to: 0, allow_blank: true
  validates_numericality_of :duration_in_minutes, greater_than_or_equal_to: 0, less_than_or_equal_to: 60,
                                                  alow_blank: true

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

  # to change
  def yunoo_title
    lms_title
  end
end
