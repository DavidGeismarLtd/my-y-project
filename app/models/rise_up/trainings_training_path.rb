# == Schema Information
#
# Table name: rise_up_trainings_training_paths
#
#  id               :bigint           not null, primary key
#  position         :integer
#  visible          :boolean          default(TRUE), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  account_id       :bigint           not null
#  training_id      :bigint           not null
#  training_path_id :bigint           not null
#
# Indexes
#
#  index_rise_up_trainings_training_paths_on_account_id        (account_id)
#  index_rise_up_trainings_training_paths_on_training_id       (training_id)
#  index_rise_up_trainings_training_paths_on_training_path_id  (training_path_id)
#
module RiseUp
  class TrainingsTrainingPath < ApplicationRecord
    include Tenantable
    # callbacks
    after_save :reset_product_cache
    after_destroy :reset_product_cache
    # associations
    belongs_to :training, class_name: 'RiseUp::Training', foreign_key: 'training_id'
    belongs_to :training_path, class_name: 'RiseUp::TrainingPath', foreign_key: 'training_path_id'
    # validations
    validates :training_id, uniqueness: { scope: :training_path_id }
    # translations
    translates :preview_video_url, :yunoo_title, type: :string
    # scopes
    default_scope { order(position: :asc) }
    scope :visible, -> { where(visible: true) }

    # to change
    def self.find_by_training_path_and_training_ids(training_path_id, training_ids)
      joins(:training)
        .where(training_path_id:)
        .where(
          "rise_up_trainings.lms_data->>'id' IN (?)",
          training_ids
        )
    end

    private

    def reset_product_cache
      Product.joins(rise_up_training_path: :trainings_training_paths)
             .where(trainings_training_paths: { id: }).each do |product|
        Rails.cache.delete_matched("*products/#{product.id}*")
        Rails.cache.delete_matched("*product_id=#{product.id}/*")
      end
    end
  end
end
