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
require 'rails_helper'

RSpec.describe CoursesProgram, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
