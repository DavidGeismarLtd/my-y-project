# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for groups
    module Module
      extend ActiveSupport::Concern

      class_methods do
        def upsert_from_rise_up(lms_module, account_id)
          base_attributes = {
            lms_data: lms_module,
            lms_id: lms_module.id,
            rise_up_training_id: ::RiseUp::Training.find_by(
              lms_id: lms_module.idtraining,
              account_id:
            ).id,
            account_id:
          }
          existing_module = find_by(lms_id: lms_module.id.to_s, account_id:)
          if existing_module
            existing_module.update!(base_attributes)
          else
            create(base_attributes.merge(translatable_attributes(lms_module, account_id)))
          end
        end

        # we initialize each language with what's sent from LMS
        def translatable_attributes(lms_module, account_id)
          account = Account.find(account_id)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_module.title
            hash["description_#{language_code}"] = lms_module.description
          end
        end
      end
    end
  end
end
