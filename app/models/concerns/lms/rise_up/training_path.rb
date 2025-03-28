# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for training_paths
    module TrainingPath
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_training_path, account)
          ActiveRecord::Base.transaction do
            training_path = ::RiseUp::TrainingPath.find_or_initialize_by(
              lms_id: lms_training_path.id,
              account_id: account.id
            )
            training_path.assign_attributes(
              lms_name: lms_training_path.title,
              lms_data: lms_training_path
            )
            training_path.save!

            create_trainings_training_path(training_path, account)

            # Associate the partner based on the "idpartner" attribute.
            associate_partner(training_path, account)
            training_path.reload
          end
        end

        def create_trainings_training_path(training_path, account)
          destroy_diff_trainings_training_path(training_path)
          lms_trainings = training_path.lms_data['trainings'] || []

          lms_trainings.each_with_index do |lms_training_data, index|
            training = ::RiseUp::Training.find_by(
              lms_id: lms_training_data['id'],
              account_id: account.id
            )
            next unless training

            association = ::RiseUp::TrainingsTrainingPath.find_or_initialize_by(
              training_id: training.id,
              training_path_id: training_path.id,
              account_id: account.id
            )
            association.position = index
            association.save!
          end
        end

        # Associate the training_path with a partner based on the "idpartner" attribute.
        # If no partner is specified or the partner is not found, remove any existing association.
        def associate_partner(training_path, account)
          # Extract the LMS partner ID from the training_path's data.
          lms_partner_id = training_path.lms_data['idpartner']

          # If no partner is specified, remove any existing partner association.
          unless lms_partner_id.present?
            ::RiseUp::PartnersTrainingPath.where(training_path_id: training_path.id, account_id: account.id).destroy_all
            return
          end

          # Find the partner using the LMS partner ID and account scope.
          partner = ::RiseUp::Partner.find_by(lms_id: lms_partner_id, account_id: account.id)

          # If the partner is not found, remove any existing partner association.
          unless partner
            ::RiseUp::PartnersTrainingPath.where(training_path_id: training_path.id, account_id: account.id).destroy_all
            return
          end

          # Create or update the partner association.
          association = ::RiseUp::PartnersTrainingPath.find_or_initialize_by(
            training_path_id: training_path.id,
            account_id: account.id
          )
          association.partner_id = partner.id
          association.save!
        end


        private

        def destroy_diff_trainings_training_path(training_path)
          Rails.logger.info "Destroying stale trainings_training_path associations for training_path #{training_path.lms_id}"
          # Gather the LMS training IDs that are still present in the LMS data
          lms_training_ids = (training_path.lms_data['trainings'] || []).map { |training| training['id'].to_s }
          # Determine which associated trainings (by their lms_id) are no longer present
          current_training_ids = training_path.trainings.pluck(:lms_id)
          training_ids_to_destroy = current_training_ids - lms_training_ids
          return if training_ids_to_destroy.empty?

          # Delete the associations whose training's lms_id is no longer in the LMS data.
          training_table = ::RiseUp::Training.table_name
          ::RiseUp::TrainingsTrainingPath
            .joins(:training)
            .where(training_path_id: training_path.id)
            .where("#{training_table}.lms_id": training_ids_to_destroy)
            .destroy_all

          Rails.logger.info "Finished destroying stale trainings_training_path associations for training_path #{training_path.lms_id}"
        end
      end
    end
  end
end
