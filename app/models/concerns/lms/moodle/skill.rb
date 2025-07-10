# frozen_string_literal: true

module Lms
  module Moodle
    # import/sync methods for skills
    module Skill
      extend ActiveSupport::Concern

      class_methods do
        def upsert_from_moodle(lms_skill, account)
          base_attributes = {
            identifier: lms_skill['shortname'],
            lms_data: lms_skill,
            lms_id: lms_skill['id'],
            account_id: account.id,
            lms_source: 'moodle'
          }

          # Find the existing skill or initialize a new one
          skill = find_by(lms_id: lms_skill['id'], account_id: account.id) || new

          # Determine if additional moodle translatable attributes need to be merged
          attributes_to_merge = skill.new_record? ? moodle_translatable_attributes(lms_skill, account) : {}

          # Assign attributes to the skill
          skill.assign_attributes(base_attributes.merge(attributes_to_merge))

          # Save the skill, raising an exception if it fails (similar to create!/update! behavior)
          skill.save!

          # Return the skill instance
          skill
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
