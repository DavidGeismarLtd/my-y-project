# frozen_string_literal: true

module Lms
  module <%= name.camelize %>
    # import/sync methods for skills
    module Skill
      extend ActiveSupport::Concern

      class_methods do
        def upsert_from_<%= name %>(lms_skill, account)
          base_attributes = {
            lms_data: lms_skill,
            lms_id: lms_skill.id,
            account_id: account.id,
            lms_source: <%= name %>
          }
          existing_skill = find_by(lms_id: lms_skill.id account_id: account.id)
          if existing_skill
            existing_skill.update!(base_attributes)
          else
            create(base_attributes.merge(<%= name %>_translatable_attributes(lms_skill, account)))
          end
        end

        def <%= name %>_translatable_attributes(lms_skill, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            # insert translatable logic here
          end
        end
      end
    end
  end
end
