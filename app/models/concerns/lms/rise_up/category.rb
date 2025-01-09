# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for skills
    module Category
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_category, account)
          base_attributes = {
            lms_id: lms_category.id,
            account_id: account.id,
            identifier: lms_category.name.parameterize,
            lms_name: lms_category.name,
            lms_data: lms_category,
            lms_source: 'rise_up',
            display_image: true
          }

          existing_category = find_by(lms_id: lms_category.id.to_s, account_id: account.id)

          if existing_category
            existing_category.update_columns(base_attributes)
          elsif find_by(identifier: base_attributes[:identifier], account_id: account.id)
            Rails.logger.warn("Category with identifier #{base_attributes[:identifier]} already exists for account #{account.id}")
          else
            new(base_attributes.merge(rise_up_translatable_attributes(lms_category, account))).save(validate: false)
          end
        end

        # we initialize each language with what's sent from LMS
        def rise_up_translatable_attributes(lms_category, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["name_#{language_code}"] = lms_category.name
          end
        end
      end
    end
  end
end
