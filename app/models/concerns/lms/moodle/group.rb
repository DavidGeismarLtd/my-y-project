module Lms
  module Moodle
    module Group
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_moodle(lms_group)
          base_attributes = {
            lms_data: lms_group,
            lms_id: lms_group.id,
            lms_name: lms_group.name,
            account_id: group.account.id
          }
          existing_group = find_by(lms_id: lms_group.id.to_s)
          if existing_group
            existing_group.update!(base_attributes)
          else
            create(base_attributes.merge(moodle_group_translatable_attributes(lms_group)))
          end
        end

        # we initialize each language with what's sent from LMS
        def moodle_group_translatable_attributes(_lms_group, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_course['displayname']
            # your attributes here
          end
        end
      end
    end
  end
end
