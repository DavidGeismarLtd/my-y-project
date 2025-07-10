# == Schema Information
#
# Table name: three_sixty_learning_paths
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
#  index_three_sixty_learning_paths_on_account_id             (account_id)
#  index_three_sixty_learning_paths_on_author_id              (author_id)
#  index_three_sixty_learning_paths_on_lms_data               (lms_data) USING gin
#  index_three_sixty_learning_paths_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_tsl_paths_on_slug_and_account_id                     (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module ThreeSixtyLearning
  class Path < ApplicationRecord
    include Lms::LearningItemSupport
    include ThreeSixtyLearning::ImageProcessing
    BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/path'.freeze
    SESSION_CLASS = 'ThreeSixtyLearning::PathSession'.freeze
    SESSION_FOREIGN_KEY = 'path_id'
    include Lms::ThreeSixtyLearning::Path
    include SessionableSupport

    store_accessor :lms_data

    has_many :steps, dependent: :destroy, class_name: 'ThreeSixtyLearning::Step'
    has_many :three_sixty_learning_path_sessions, class_name: 'ThreeSixtyLearning::PathSession', dependent: :destroy
    has_many :visible_steps, lambda {
      visible
    }, class_name: 'ThreeSixtyLearning::Step'

    alias visible_elements visible_steps
    def available_seats_count
      nil
    end

    def preload_course_content_associations
      { three_sixty_learning_steps: :string_translations }
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
