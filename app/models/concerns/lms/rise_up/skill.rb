# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for skills
    module Skill
      extend ActiveSupport::Concern

      def retrieve_from_lms
        account
          .lms_client
          .get_skill(_id)
      end

      class_methods do
        def upsert_from_rise_up(lms_skill, account_id)
          base_attributes = {
            lms_data: lms_skill,
            lms_id: lms_skill.id,
            account_id:,
            lms_source: 'rise_up'
          }
          existing_skill = find_by(lms_id: lms_skill.id.to_s, account_id:)
          if existing_skill
            existing_skill.update!(base_attributes)
          else
            create(base_attributes.merge(translatable_attributes(lms_skill, account_id)))
          end
        end

        def translatable_attributes(lms_skill, account_id)
          account = Account.find(account_id)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_name_#{language_code}"] = lms_skill.name
          end
        end
      end
    end
  end
end
