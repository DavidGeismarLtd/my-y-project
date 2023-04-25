# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module ModuleSupport
    extend ActiveSupport::Concern

    included do
      include LearningItemSupport
      include Tenantable
      validates :preview_video_url, format: { without: /\s/ }, allow_blank: true
      validates :lms_id, uniqueness: { scope: :account_id }
      # translations
      translates :preview_video_url, :yunoo_title, type: :string, fallback_proc: proc {
        ActsAsTenant&.current_tenant&.default_locale&.to_sym
      }
      translates :description, type: :text, fallback_proc: proc {
                                                             ActsAsTenant.current_tenant&.default_locale&.to_sym
                                                           }
      # validations
      validates_with EmbeddedVideoValidator
    end
  end
end
