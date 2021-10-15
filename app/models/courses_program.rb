class CoursesProgram < ApplicationRecord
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
