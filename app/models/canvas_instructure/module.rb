# == Schema Information
#
# Table name: canvas_instructure_modules
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer          default(0)
#  lifecycle           :string           default("live"), not null
#  lms_data            :jsonb
#  lms_name            :string
#  position            :integer
#  slug                :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  course_id           :bigint           not null
#  lms_id              :string
#
# Indexes
#
#  index_canvas_instructure_modules_on_account_id             (account_id)
#  index_canvas_instructure_modules_on_course_id              (course_id)
#  index_canvas_instructure_modules_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_canvas_instructure_modules_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (course_id => canvas_instructure_courses.id)
#
module CanvasInstructure
  class Module < ApplicationRecord
    include Lms::CanvasInstructure::Module
    include Lms::ModuleSupport
    belongs_to :course, foreign_key: 'course_id', class_name: 'CanvasInstructure::Course'

    def self.table_name_prefix
      'canvas_instructure_'
    end
  end
end
