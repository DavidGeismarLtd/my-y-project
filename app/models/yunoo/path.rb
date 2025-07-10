# == Schema Information
#
# Table name: yunoo_paths
#
#  id         :bigint           not null, primary key
#  identifier :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_paths_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_yunoo_paths_on_account_id           (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module Yunoo
  class Path < ApplicationRecord
    include SkillsSupport
    include IdentifierSupport
    DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'.freeze
    has_one_attached :image_cover, dependent: :detach

    self.table_name = 'yunoo_paths'
    include Tenantable

    has_many :paths_steps, lambda {
                             order(position: :asc)
                           }, dependent: :destroy, class_name: 'Yunoo::PathsStep', foreign_key: 'yunoo_path_id'
    has_many :courses, through: :paths_steps, source: :step, source_type: 'Yunoo::Course', class_name: 'Yunoo::Course'

    translates :name, type: :string
    translates :description, type: :text

    def image_from_lms(options = {})
      return image_cover_url_with_fallbacks(options) if image_cover.attached?
    end

    def is_yunoo?
      true
    end

    def has_image_from_lms?
      true
    end

    def short_yunoo_title
      name.truncate(69)
    end

    def lms_access_url
      Rails.application.routes.url_helpers.yunoo_path_path(I18n.locale, self)
    end

    def lms_name
      name
    end

    def total_steps
      @total_steps ||= paths_steps.count
    end

    def image_cover_url_with_fallbacks(options = {})
      if image_cover.attached?
        return ActionController::Base.helpers.cl_image_path(image_cover.key,
                                                            options.merge!(secure: true))
      end

      Product::DEFAULT_IMG_COVER
    end

    def visible_elements
      courses
    end

    def preload_course_content_associations
      {}
    end

    def sessionable?
      false
    end

    def has_course_content?
      true
    end
  end
end
