# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for programs
    module Training
      extend ActiveSupport::Concern
      class_methods do
        # TODO: check if this is actually doing what we want
        # if yest all LMSs should implement that ahah
         def upsert_from_rise_up(lms_training, account)
          attrs = {
            lms_id:   lms_training.id.to_s,           # normalize as String
            lms_name: lms_training.title,
            lms_data: lms_training,
            account_id: account.id
          }.merge(rise_up_translatable_attributes(lms_training, account))

          training = find_or_initialize_by(lms_id: lms_training.id.to_s, account_id: account.id)
          training.assign_attributes(attrs)
          training.save! # raises if invalid

          associate_partners(training, lms_training, account)
          training.reload
        end

        def rise_up_translatable_attributes(lms_training, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_training.name
            hash["description_#{language_code}"] = lms_training.description
          end
        end

        def associate_partners(training, lms_training, account)
          partner_ids = lms_training.scopes.filter_map { |scope| scope['partner'] }.uniq

          # Delete associations that are no longer in the current scope.
          ::RiseUp::PartnersTraining.where(training_id: training.id, account_id: account.id)
            .where.not(partner_id: partner_ids.presence)
            .delete_all

          return if partner_ids.empty?

          partners = ::RiseUp::Partner.where(lms_id: partner_ids, account_id: account.id)
          return if partners.empty?

          partners.each do |partner|
            association = ::RiseUp::PartnersTraining.find_or_initialize_by(
              training_id: training.id,
              partner_id: partner.id,
              account_id: account.id
            )
            association.updated_at = Time.current
            association.save!
          end
        end  
      end
    end
  end
end
