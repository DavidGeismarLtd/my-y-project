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
            identifier: lms_category['name'].parameterize,
            account_id: account.id,
            lms_data: lms_category,
            lms_source: 'moodle'
          }

          # Find the existing category or initialize a new one
          category = find_by(lms_id: lms_category['id'], account_id: account.id) || new

          # Merge additional attributes for new records
          attributes_to_merge = category.new_record? ? moodle_translatable_attributes(lms_category, account) : {}

          # Assign attributes
          category.assign_attributes(base_attributes.merge(attributes_to_merge))

          if category.persisted?
            # Use update_columns to bypass callbacks and validations for existing records
            category.update_columns(base_attributes)
          else
            # Directly save the new record without validation as per original behavior
            category.save(validate: false)
          end

          # Return the category instance
          category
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
