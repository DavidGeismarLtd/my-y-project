# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for training_paths
    module TrainingPath
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_training_path, account)
          upsert(
            {
              lms_id: lms_training_path.id,
              lms_name: lms_training_path.title,
              lms_data: lms_training_path,
              account_id: account.id
            },
            unique_by: %i[lms_id account_id]
          )

          training_path = find_by(lms_id: lms_training_path.id, account_id: account.id)
          raise "Training path not found for #{lms_training_path.id}" unless training_path

          create_trainings_training_path(training_path, account.id)
        end

        # trainings are created beforehand during the sync process
        # we just need to create a trainings_training_path
        # lms_data:
        # {"id"=>116748,
        #  "img"=>nil,
        #  "title"=>"Core Leadership training_path 2024 St. Louis cohort ",
        #  "logger"=>
        #   {"level"=>0,
        #    "logdev"=>{"dev"=>"#<IO:0x00000001054497c8>", "binmode"=>false, "filename"=>nil, "mon_data"=>{}, "shift_age"=>nil, "shift_size"=>nil, "shift_period_suffix"=>nil, "mon_data_owner_object_id"=>41580},
        #    "progname"=>nil,
        #    "formatter"=>nil,
        #    "level_override"=>{},
        #    "default_formatter"=>{"datetime_format"=>nil}},
        #  "pathref"=>nil,
        #  "trainings"=>[{"id"=>1034215}],
        #  "sequential"=>false,
        #  "description"=>"",
        #  "creationdate"=>"2024-07-15 19:55:05",
        #  "forumcategory"=>true,
        #  "modificationdate"=>"2024-07-22 15:31:43"},
        def create_trainings_training_path(training_path, account_id)
          destroy_diff_trainings_training_path(training_path)
          training_path.lms_data['trainings'].each_with_index do |training, index|
            training = ::RiseUp::Training.find_by(
              lms_id: training['id'],
              account_id:
            )
            next unless training

            existing_trainings_training_path = ::RiseUp::TrainingsTrainingPath.find_by(
              training_id: training.id,
              training_path_id: training_path.id
            )
            if existing_trainings_training_path
              existing_trainings_training_path.update(position: index)
              next
            end
            ::RiseUp::TrainingsTrainingPath.create(
              position: index,
              training_id: training.id,
              training_path_id: training_path.id,
              account_id:
            )
          end
        end

        private

        def destroy_diff_trainings_training_path(training_path)
          puts "--------destroying diff trainings_training_path or training_path #{training_path.lms_id}----------"
          training_ids = trainings_training_path_to_destroy_training__ids(training_path)
          return unless training_ids.present?

          ::RiseUp::TrainingsTrainingPath
            .find_by_training_path_and_training_ids(training_path.id, training_ids)
            .destroy_all
          puts "--------finished destroying diff trainings_training_paths for training_path #{training_path.lms_id}----------"
        end

        def trainings_training_path_to_destroy_training__ids(training_path)
          current_training_ids = training_path.trainings.pluck(:lms_id)
          return [] if current_training_ids.blank?

          current_training_ids - training_path.lms_data['trainings'].map { |training| training['id'].to_s }
        end
      end
    end
  end
end
