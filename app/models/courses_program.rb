class CoursesProgram < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :course
  belongs_to :program
  validates :course_id, uniqueness: { scope: :program_id }
  validate :uniqueness_course_program_position, on: :create

  def uniqueness_course_program_position
    if CoursesProgram.find_by(
      course_id: course.id,
      program_id: program.id,
      position: position
    )
      errors.add(
        :not_unique,
        'only one course program combination course program position'
      )
    end
  end
end
