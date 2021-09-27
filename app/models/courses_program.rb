class CoursesProgram < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :course
  belongs_to :program
  validates :course_id, uniqueness: { scope: :program_id }
end
