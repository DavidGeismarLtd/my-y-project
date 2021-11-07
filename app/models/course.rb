# == Schema Information
#
# Table name: courses
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_courses_on_lms_data  (lms_data) USING gin
#
class Course < ApplicationRecord
  include Lms::Course
  has_many :courses_programs, dependent: :destroy
  has_many :programs, through: :courses_programs
  store_accessor :lms_data, :name, :_id
end
