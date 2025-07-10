module Lms
  module Moodle
    module Module
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_moodle(lms_module, section, index)
          base_attributes = {
            lms_data: lms_module,
            lms_id: lms_module['id'],
            lms_name: lms_module['name'],
            account_id: section.account.id,
            section_id: section.id,
            position: index
          }

          # Find the existing module
          mod = find_by(lms_id: lms_module['id'].to_s, section_id: section.id)

          if mod
            # Update without checking for uniqueness to avoid validation error on self
            mod.assign_attributes(base_attributes)
            mod.save!(validate: false) # Use with caution!
          else
            # For new records, validation applies normally
            mod = create!(base_attributes.merge(moodle_module_translatable_attributes(lms_module, section.account)))
          end

          mod
        end

        # we initialize each language with what's sent from LMS
        def moodle_module_translatable_attributes(lms_module, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_module['name']
            # your attributes here
          end
        end
      end
    end
  end
end
