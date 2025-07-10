# == Schema Information
#
# Table name: canvas_instructure_sections
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lifecycle             :string           default("live")
#  lms_data              :jsonb
#  lms_name              :string
#  slug                  :string
#  start_date            :datetime
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  course_id             :bigint           not null
#  lms_id                :string
#
# Indexes
#
#  index_can_sections_on_lms_id_and_account_id               (lms_id,account_id) UNIQUE
#  index_canvas_instructure_sections_on_account_id           (account_id)
#  index_canvas_instructure_sections_on_course_id            (course_id)
#  index_canvas_instructure_sections_on_slug_and_account_id  (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (course_id => canvas_instructure_courses.id)
#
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
