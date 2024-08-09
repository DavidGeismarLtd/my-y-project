# == Schema Information
#
# Table name: three_sixty_learning_courses
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer          default(0)
#  lifecycle           :string           default("live")
#  lms_data            :jsonb            not null
#  lms_name            :string
#  slug                :string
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
    include Lms::ThreeSixtyLearning::Course
    include Lms::ModuleSupport
    after_save :reset_product_cache
    after_destroy :reset_product_cache
    # associations
    has_many :courses_programs, dependent: :destroy
    has_many :programs, through: :courses_programs
    # lms_data accessors
    store_accessor :lms_data, :name, :_id

    private

    def reset_product_cache
      Product.joins(three_sixty_learning_program: :courses)
             .where(courses: { id: }).each do |product|
        Rails.cache.delete_matched("*products/#{product.id}*")
        Rails.cache.delete_matched("*product_id=#{product.id}/*")
      end
    end
  end
end
