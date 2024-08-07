# == Schema Information
#
# Table name: moodle_sections
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer          default(0)
#  lifecycle           :string           default("live")
#  lms_data            :jsonb            not null
#  lms_name            :string
#  position            :integer
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  course_id           :bigint           not null
#  lms_id              :string
#
# Indexes
#
#  index_moodle_sections_on_account_id             (account_id)
#  index_moodle_sections_on_course_id              (course_id)
#  index_moodle_sections_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (course_id => moodle_courses.id)
#
module Moodle
  class Section < ApplicationRecord
    include LearningItemSupport
    include Lms::Moodle::Section
    include Lms::ModuleSupport
    belongs_to :course, foreign_key: 'course_id', class_name: 'Moodle::Course'
    has_many :modules, class_name: 'Moodle::Module', dependent: :destroy, foreign_key: 'section_id'
    validates :course, presence: true

    alias modules visible_elements

    def preload_course_content_associations
      { modules: :string_translations }
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
