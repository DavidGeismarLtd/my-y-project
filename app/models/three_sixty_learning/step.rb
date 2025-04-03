# == Schema Information
#
# Table name: three_sixty_learning_steps
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer
#  lifecycle           :string           default("live")
#  lms_data            :jsonb            not null
#  lms_name            :string
#  position            :integer          default(0), not null
#  visible             :boolean          default(TRUE)
#  account_id          :bigint           not null
#  lms_id              :string           not null
#  path_id             :bigint           not null
#
# Indexes
#
#  index_three_sixty_learning_steps_on_account_id          (account_id)
#  index_three_sixty_learning_steps_on_lms_id_and_path_id  (lms_id,path_id) UNIQUE
#  index_three_sixty_learning_steps_on_path_id             (path_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (path_id => three_sixty_learning_paths.id)
#
module ThreeSixtyLearning
  class Step < ApplicationRecord
    include Lms::ModuleSupport
    after_save :reset_product_cache
    after_destroy :reset_product_cache
    # associations
    belongs_to :path, class_name: 'ThreeSixtyLearning::Path'
    # lms_data accessors
    store_accessor :lms_data, :title, :type

    default_scope { order(position: :asc) }

    scope :visible, -> { where(visible: true) }
    # ...
    self.skip_uniqueness_validation = true

    def self.upsert_from_360(lms_step, path, account_id, index)
      return unless lms_step['_id']

      base_attributes = {
        lms_data: lms_step,
        lms_name: lms_step['title'],
        lms_id: lms_step['_id'],
        path_id: path.id,
        position: index
      }
      existing_step = find_by(lms_id: lms_step['_id'], path_id: path.id, account_id:)

      if existing_step
        existing_step.update!(base_attributes)
      else
        account = Account.find(account_id)
        extra_attributes = translatable_attributes_for(lms_step, account).merge!(account_id:)
        create!(base_attributes.merge(extra_attributes))
      end
    end

    # we initialize each language with what's sent from LMS
    def self.translatable_attributes_for(lms_step, account)
      account.available_languages_codes.each_with_object({}) do |language_code, hash|
        hash["yunoo_title_#{language_code}"] = lms_step['title']
      end
    end

    def reset_product_cache
      Product.joins(three_sixty_learning_path: :steps).where(
        steps: { id: }
      ).each do |product|
        Rails.cache.delete_matched("*products/#{product.id}*")
        Rails.cache.delete_matched("*product_id=#{product.id}/*")
      end
    end
  end
end


riseupcontent = Account.find_by_name("riseupcontent")
riseupcontent.products.each do |product|
  product.update(
    duration_in_minutes: product.learning_item.lms_data["eduduration"],
  )
end