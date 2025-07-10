module Lms
  module Moodle
    module Section
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_moodle(lms_section, course, index)
          base_attributes = {
            lms_data: lms_section,
            lms_id: lms_section['id'],
            lms_name: lms_section['name'],
            account_id: course.account.id,
            course_id: course.id,
            position: index
          }
          # Find the existing section or initialize a new one
          section = find_by(lms_id: lms_section['id'], course_id: course.id) || new

          # Merge additional attributes for new records
          attributes_to_merge = if section.new_record?
                                  moodle_section_translatable_attributes(lms_section,
                                                                         course.account)
                                else
                                  {}
                                end

          # Update attributes regardless of the section being new or existing
          section.attributes = base_attributes.merge(attributes_to_merge)

          # Save the section, raise an exception if it fails (to mimic create!/update! behavior)
          section.save!

          # Return the section
          section
        end

        # we initialize each language with what's sent from LMS
        def moodle_section_translatable_attributes(lms_section, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_section['name']
          end
        end
      end
    end
  end
end
