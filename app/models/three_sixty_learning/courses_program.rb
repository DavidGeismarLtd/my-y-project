# == Schema Information
#
# Table name: three_sixty_learning_courses_programs
#
#  id                :bigint           not null, primary key
#  position          :integer
#  preview_video_url :string
#  visible           :boolean          default(TRUE), not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint           not null
#  course_id         :bigint           not null
#  program_id        :bigint           not null
#
# Indexes
#
#  index_360_courses_programs_on_account_id            (account_id)
#  index_360_courses_programs_on_course_id             (course_id)
#  index_360_courses_programs_on_program_id            (program_id)
#  index_courses_programs_on_course_id_and_program_id  (course_id,program_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (course_id => three_sixty_learning_courses.id)
#  fk_rails_...  (program_id => three_sixty_learning_programs.id)
#
module ThreeSixtyLearning
  class CoursesProgram < ApplicationRecord
    include Tenantable
    # callbacks
    after_save :reset_product_cache
    after_destroy :reset_product_cache
    # associations
    belongs_to :course, class_name: 'ThreeSixtyLearning::Course', foreign_key: 'course_id'
    belongs_to :program, class_name: 'ThreeSixtyLearning::Program', foreign_key: 'program_id'
    # validations
    validates :course_id, uniqueness: { scope: :program_id }
    # translations
    translates :preview_video_url, :yunoo_title, type: :string
    # scopes
    default_scope { order(position: :asc) }
    scope :visible, -> { where(visible: true) }

    def self.find_by_program_and_course_ids(program_id, course_ids)
      joins(:course)
        .where(program_id:)
        .where(
          "three_sixty_learning_courses.lms_data->>'_id' IN (?)",
          course_ids
        )
    end

    private

    def reset_product_cache
      Product.joins(three_sixty_learning_program: :courses_programs)
             .where(courses_programs: { id: }).each do |product|
        Rails.cache.delete_matched("*products/#{product.id}*")
        Rails.cache.delete_matched("*product_id=#{product.id}/*")
      end
    end
  end
end
