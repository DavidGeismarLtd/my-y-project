# frozen_string_literal: true

require 'open-uri'
module Lms
  module ThreeSixtyLearning
    # import/sync methods for learning_paths
    module Path
      extend ActiveSupport::Concern
      include ImageProcessingSupport

      def retrieve_from_lms
        account
          .lms_client
          .get_path(_id)
      end

      class_methods do
        def upsert_from_360(lms_learning_path, account)
          existing_learning_path = find_by(
            lms_id: lms_learning_path._id,
            account_id: account.id
          )
          if existing_learning_path
            existing_learning_path.assign_attributes(
              lms_name: lms_learning_path.name,
              lms_data: lms_learning_path,
              default_lms_image: existing_learning_path.default_image_config
            )
            existing_learning_path.save(validate: false)
            create_path_skills(existing_learning_path, account.id)
            create_steps(existing_learning_path, account.id)
          else
            create_from_360(lms_learning_path, account.id)
          end
        end

        def create_path_skills(path, account_id)
          path.lms_data['skillIds'].each do |skill_id|
            LearningItemsSkill.create(
              learning_item: path,
              account_id:,
              skill: ::Skill.find_by(
                lms_id: skill_id,
                account_id:
              )
            )
          end
        end

        def create_steps(path, account_id)
          path.lms_data['steps'].each_with_index do |step, index|
            ::ThreeSixtyLearning::Step.upsert_from_360(step, path, account_id, index)
          end
        end

        def create_from_360(lms_learning_path, account_id)
          learning_path = new(
            lms_id: lms_learning_path._id,
            lms_data: lms_learning_path,
            lms_name: lms_learning_path.name,
            account_id:
          )
          learning_path.default_lms_image = learning_path.default_image_config
          learning_path.save!
          create_path_skills(learning_path, account_id)
          create_steps(learning_path, account_id)
        end
      end
    end
  end
end
