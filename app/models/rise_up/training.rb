# == Schema Information
#
# Table name: rise_up_trainings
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
#  index_rise_up_trainings_on_account_id             (account_id)
#  index_rise_up_trainings_on_lms_data               (lms_data) USING gin
#  index_rise_up_trainings_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_trainings_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module RiseUp
  class Training < ApplicationRecord
    include Lms::LearningItemSupport
    SESSION_CLASS = 'RiseUp::Session'
    SESSION_FOREIGN_KEY = 'rise_up_training_id'
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::Training
    include SessionableSupport
    store_accessor :lms_data, :title, :banner, :img, :eduduration
    has_many :rise_up_session_groups, class_name: 'RiseUp::SessionGroup', dependent: :destroy,
                                      foreign_key: 'rise_up_training_id'
    has_many :modules, class_name: 'RiseUp::Module', dependent: :destroy, foreign_key: 'rise_up_training_id'

    has_many :trainings_training_paths, dependent: :destroy

    #  Comes from the moduleSupport Interface
    # has training_path can have many trainings
    # this object is kind of hybrid

    validates :preview_video_url, format: { without: /\s/ }, allow_blank: true
    # translations
    translates :preview_video_url, :yunoo_title, type: :string
    translates :description, type: :text
    # validations
    validates_with EmbeddedVideoValidator

    after_commit :reset_cache

    alias visible_elements modules

    def short_yunoo_title
      <<~SHORT_YUNOO_TITLE
        #{I18n.t('activerecord.models.rise_up/training.one')} \
        - #{lms_name.truncate(50)}
      SHORT_YUNOO_TITLE
    end

    def preload_course_content_associations
      { modules: %i[string_translations text_translations] }
    end

    def reset_cache
      Rails.cache.delete_matched("*#{self.class.name.underscore.pluralize}/#{id}*")
    end

    def maglev_label
      title
    end

    def maglev_image
      img
    end

    def self.maglev_fetch_rise_up_trainings(site:, keyword:, max_items:)
      ActsAsTenant.current_tenant.rise_up_trainings.where('lms_name ILIKE ?',
                                                          "%#{keyword}%").order(:lms_name).limit(max_items)
    end

    def duration_in_minutes
      eduduration
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
