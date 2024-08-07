# frozen_string_literal: true

# == Schema Information
#
# Table name: three_sixty_learning_programs
#
#  id                :bigint           not null, primary key
#  default_lms_image :jsonb            not null
#  lifecycle         :string           default("live")
#  lms_data          :jsonb            not null
#  lms_name          :string
#  slug              :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint           not null
#  author_id         :bigint
#  lms_id            :string           not null
#
# Indexes
#
#  index_three_sixty_learning_programs_on_account_id             (account_id)
#  index_three_sixty_learning_programs_on_author_id              (author_id)
#  index_three_sixty_learning_programs_on_lms_data               (lms_data) USING gin
#  index_three_sixty_learning_programs_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_tsl_programs_on_slug_and_account_id                     (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (author_id => authors.id)
#
module ThreeSixtyLearning
  class Program < ApplicationRecord
    include Lms::LearningItemSupport
    include ThreeSixtyLearning::ImageProcessing
    BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    SESSION_CLASS = 'ThreeSixtyLearning::Session'
    SESSION_FOREIGN_KEY = 'program_id'
    include Lms::ThreeSixtyLearning::Program
    include SessionableSupport
    store_accessor :lms_data, :name, :elements, :_id
    has_many :courses_programs, dependent: :destroy
    has_many :courses, through: :courses_programs
    has_many :visible_courses_programs, -> { where(visible: true) }, class_name: 'CoursesProgram'

    def visible_courses
      Course.joins(:courses_programs)
            .where(
              courses_programs: {
                visible: true,
                program_id: id
              }
            ).distinct
    end

    alias visible_elements visible_courses

    def fully_booked_on_lms?
      false
    end

    def preload_course_content_associations
      { visible_courses_programs: { course: %i[string_translations text_translations] } }
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
