class Course < ApplicationRecord
  include Lms::Course
  has_many :courses_programs, dependent: :destroy
  has_many :programs, through: :courses_programs
  store_accessor :lms_data, :name, :_id
end
