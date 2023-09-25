# frozen_string_literal: true

module Lms
  module Moodle
    # import/sync methods for skills
    module Skill
      extend ActiveSupport::Concern

      class_methods do
        def upsert_from_moodle(lms_skill, account)
          base_attributes = {
            lms_data: lms_skill,
            lms_id: lms_skill['id'],
            account_id: account.id,
            lms_source: 'moodle'
          }
          existing_skill = find_by(lms_id: lms_skill['id'], account_id: account.id)
          if existing_skill
            existing_skill.update!(base_attributes)
            existing_skill
          else
            create(base_attributes.merge(moodle_translatable_attributes(lms_skill, account)))
          end
        end

        def moodle_translatable_attributes(lms_skill, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_name_#{language_code}"] = lms_skill['shortname']
          end
        end
      end
    end
  end
end
