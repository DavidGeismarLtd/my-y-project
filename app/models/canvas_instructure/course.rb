# == Schema Information
#
# Table name: canvas_instructure_courses
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_canvas_courses_on_slug_and_account_id                (slug,account_id) UNIQUE
#  index_canvas_instructure_courses_on_account_id             (account_id)
#  index_canvas_instructure_courses_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module CanvasInstructure
  class Course < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::CanvasInstructure::Course
    SESSION_CLASS = 'CanvasInstructure::Section'
    SESSION_FOREIGN_KEY = 'course_id'
    include SessionableSupport
    # associations
    has_many :modules, class_name: 'CanvasInstructure::Module', dependent: :destroy, foreign_key: 'course_id'

    alias visible_elements modules
    def sessionable?
      true
    end

    def self.table_name_prefix
      'canvas_instructure_'
    end
  end
end
