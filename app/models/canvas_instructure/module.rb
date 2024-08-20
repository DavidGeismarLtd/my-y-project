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
