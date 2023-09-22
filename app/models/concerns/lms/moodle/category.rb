# frozen_string_literal: true

module Lms
  module Moodle
    # import/sync methods for skills
    module Category
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_moodle(lms_category, account)
          base_attributes = {
            lms_id: lms_category['id'],
            lms_name: lms_category['name'],
            account_id: account.id,
            lms_data: lms_category,
            lms_source: 'moodle'
          }

          existing_category = find_by(lms_id: lms_category['id'], account_id: account.id)

          if existing_category
            existing_category.update_columns(base_attributes)
          else
            new(base_attributes.merge(moodle_translatable_attributes(lms_category, account))).save(validate: false)
          end
        end

        # we initialize each language with what's sent from LMS
        def moodle_translatable_attributes(lms_category, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["name_#{language_code}"] = lms_category['name']
            hash["description_#{language_code}"] = lms_category['description']
          end
        end
      end
    end
  end
end
