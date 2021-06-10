class Course < ApplicationRecord
  include Lms::Course
  has_many :courses_programs, dependent: :destroy
  has_many :programs, through: :courses_programs
end
