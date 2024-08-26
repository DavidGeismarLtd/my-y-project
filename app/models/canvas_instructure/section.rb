module CanvasInstructure
  class Section < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::CanvasInstructure::Section
    include SessionSupport
    belongs_to :course

    has_many :canvas_instructure_products_sections, class_name: 'CanvasInstructure::ProductsSection'

    def self.table_name_prefix
      'canvas_instructure_'
    end

    def sessionable
      program
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
