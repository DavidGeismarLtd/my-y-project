# == Schema Information
#
# Table name: rise_up_training_paths
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string           not null
#
# Indexes
#
#  index_rise_up_training_paths_on_account_id             (account_id)
#  index_rise_up_training_paths_on_lms_data               (lms_data) USING gin
#  index_rise_up_training_paths_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_training_paths_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module RiseUp
  class TrainingPath < ApplicationRecord
    include Lms::LearningItemSupport
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::TrainingPath
    # include SessionableSupport

    store_accessor :lms_data

    has_many :trainings_training_paths, dependent: :destroy

    has_many :trainings, through: :trainings_training_paths, dependent: :destroy, class_name: 'RiseUp::Training'

    has_many :visible_trainings_training_paths, -> { where(visible: true) }, class_name: 'TrainingTrainingPath'

    def visible_trainings
      Training.joins(:trainings_training_paths)
              .where(
                trainings_training_paths: {
                  visible: true,
                  training_path_id: id
                }
              ).distinct
    end

    alias visible_elements visible_trainings

    def sessionable?
      false
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
