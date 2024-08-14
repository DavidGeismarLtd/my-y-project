# == Schema Information
#
# Table name: three_sixty_learning_path_sessions
#
#  id         :bigint           not null, primary key
#  end_date   :datetime
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  slug       :string
#  start_date :datetime
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string           not null
#  path_id    :bigint           not null
#
# Indexes
#
#  index_360_path_sessions_on_lms_id_account_id            (lms_id,account_id) UNIQUE
#  index_three_sixty_learning_path_sessions_on_account_id  (account_id)
#  index_three_sixty_learning_path_sessions_on_lms_data    (lms_data) USING gin
#  index_three_sixty_learning_path_sessions_on_path_id     (path_id)
#  index_tsl_path_sessions_on_slug_and_account_id          (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (path_id => three_sixty_learning_paths.id)
#  fk_rails_...  (path_id => three_sixty_learning_paths.id)
#
module ThreeSixtyLearning
  class PathSession < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::ThreeSixtyLearning::PathSession
    include SessionSupport
    store_accessor :lms_data, :pathName, :pathId, :pathName, :startDate, :sourceLang, :sessionName, :endDate,
                   :hasUserLimit, :userLimit, :name, :sessionName, :sessionId
    belongs_to :path, optional: true
    scope :available_seats, -> { self }
    has_many :three_sixty_learning_products_path_sessions, class_name: 'ThreeSixtyLearning::ProductsPathSession',
                                                           dependent: :destroy

    def _id
      sessionId
    end

    def sessionable
      path
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
