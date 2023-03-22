# == Schema Information
#
# Table name: three_sixty_learning_courses
#
#  id                  :bigint           not null, primary key
#  duration_in_hours   :integer          default(0)
#  duration_in_minutes :integer          default(0)
#  lms_data            :jsonb            not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint
#  lms_id              :string
#
# Indexes
#
#  index_three_sixty_learning_courses_on_account_id             (account_id)
#  index_three_sixty_learning_courses_on_lms_data               (lms_data) USING gin
#  index_three_sixty_learning_courses_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
module ThreeSixtyLearning
  class Course < ApplicationRecord
    include LearningItemSupport
    include Lms::ThreeSixtyLearning::Course
    include Tenantable

    # translations
    translates :preview_video_url, :yunoo_title, type: :string, fallback_proc: proc {
      ActsAsTenant&.current_tenant&.default_locale&.to_sym
    }
    translates :description, type: :text, fallback_proc: proc {
                                                           ActsAsTenant.current_tenant&.default_locale&.to_sym
                                                         }
    # validations
    validates_with EmbeddedVideoValidator
    validates :preview_video_url, format: { without: /\s/ }, allow_blank: true
    validates :lms_id, uniqueness: { scope: :account_id }
    # associations
    has_many :courses_programs, dependent: :destroy
    has_many :programs, through: :courses_programs
    # lms_data accessors
    store_accessor :lms_data, :name, :_id
  end
end
