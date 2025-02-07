# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for groups
    module Module
      extend ActiveSupport::Concern

      class_methods do
        def upsert_from_rise_up(lms_module, account)
          training = ::RiseUp::Training.find_by(lms_id: lms_module.idtraining, account_id: account.id)

          return unless training

          base_attributes = {
            lms_data: lms_module,
            lms_id: lms_module.id,
            lms_name: lms_module.title,
            rise_up_training_id: training.id,
            account_id: account.id,
            position: lms_module.position
          }
          existing_module = find_by(lms_id: lms_module.id.to_s, account_id: account.id)
          if existing_module
            existing_module.update!(base_attributes.merge(rise_up_translatable_attributes(lms_module, account)))
          else
            create(base_attributes.merge(rise_up_translatable_attributes(lms_module, account)))
          end
        end

        # we initialize each language with what's sent from LMS
        def rise_up_translatable_attributes(lms_module, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_module.title
            hash["description_#{language_code}"] = Nokogiri::HTML(lms_module.description).text
          end
        end
      end
    end
  end
end
