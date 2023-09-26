# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module ModuleSupport
    extend ActiveSupport::Concern

    included do
      include Tenantable
      include LifecycleSupport
      # not necessary
      # include LmsBaseValidations
      validates :preview_video_url, format: { without: /\s/ }, allow_blank: true
      # translations
      translates :preview_video_url, :yunoo_title, type: :string
      translates :description, type: :text
      # validations
      validates_with EmbeddedVideoValidator
    end
  end
end
