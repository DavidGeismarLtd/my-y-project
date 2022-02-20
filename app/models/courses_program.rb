# == Schema Information
#
# Table name: courses_programs
#
#  id                :bigint           not null, primary key
#  position          :integer
#  preview_video_url :string
#  visible           :boolean          default(TRUE)
#  yunoo_title       :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint
#  course_id         :bigint           not null
#  program_id        :bigint           not null
#
# Indexes
#
#  index_courses_programs_on_account_id  (account_id)
#  index_courses_programs_on_course_id   (course_id)
#  index_courses_programs_on_program_id  (program_id)
#
# Foreign Keys
#
#  fk_rails_...  (course_id => courses.id)
#  fk_rails_...  (program_id => programs.id)
#
class CoursesProgram < ApplicationRecord
  default_scope { order(position: :asc) }
  translates :preview_video_url, :yunoo_title, type: :string, fallback_proc: proc {
                                                                               ActsAsTenant&.current_tenant&.default_locale&.to_sym
                                                                             }
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :course
  belongs_to :program
  validates :course_id, uniqueness: { scope: :program_id }
  validates_with EmbeddedVideoValidator
  validates :preview_video_url, format: { without: /\s/ }, allow_blank: true

  def self.find_by_program_and_course_ids(program_id, course_ids)
    joins(:course)
      .where(program_id: program_id)
      .where(
        "courses.lms_data->>'_id' IN (?)",
        course_ids
      )
  end
end
