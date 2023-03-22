# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for training_paths
    module TrainingPath
      extend ActiveSupport::Concern
      # include ImageProcessingSupport

      # def retrieve_from_lms
      #   account
      #     .lms_client
      #     .get_path(_id)
      # end

      class_methods do
        def create_or_update_from_rise_up(lms_training_path, account_id)
          existing_training_path = find_by(
            lms_id: lms_training_path.id,
            account_id:
          )
          if existing_training_path
            existing_training_path.assign_attributes(
              lms_name: lms_training_path.title,
              lms_data: lms_training_path
              # default_lms_image: existing_training_path.default_image_config
            )
            existing_training_path.save(validate: false)
            # create_path_skills(existing_training_path, account_id)
          else
            create_from_rise_up(lms_training_path, account_id)
          end
        end

        # def create_path_skills(path, account_id)
        #   path.lms_data['skillIds'].each do |skill_id|
        #     LearningItemsSkill.create(
        #       learning_item: path,
        #       account_id:,
        #       skill: ::ThreeSixtyLearning::Skill.find_by(
        #         lms_id: skill_id,
        #         account_id:
        #       )
        #     )
        #   end
        # end

        def create_from_rise_up(lms_training_path, account_id)
          training_path = new(
            lms_id: lms_training_path.id,
            lms_data: lms_training_path,
            lms_name: lms_training_path.title,
            account_id:
          )
          # training_path.default_lms_image = training_path.default_image_config
          training_path.save!
          # create_path_skills(training_path, account_id)
        end

        # def find_or_create_author(lms_program, account_id)
        #   author = Author.find_by_lms_id(lms_program.authorId)
        #   return author if author
        #
        #   Author.new(email: lms_program.author, account_id: account_id).tap do |a|
        #     a.save(validate: false)
        #   end
        # end
      end
    end
  end
end
