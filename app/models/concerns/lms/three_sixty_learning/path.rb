# frozen_string_literal: true

require 'open-uri'
module Lms
  module ThreeSixtyLearning
    # import/sync methods for learning_paths
    module Path
      extend ActiveSupport::Concern
      include Lms::ImageProcessingSupport

      def retrieve_from_lms
        account
          .lms_client
          .get_path(_id)
      end

      class_methods do
        def create_or_update_from_360(lms_learning_path, account_id)
          existing_learning_path = find_by(
            lms_id: lms_learning_path._id,
            account_id:
          )
          if existing_learning_path
            existing_learning_path.assign_attributes(
              lms_name: lms_learning_path.name,
              lms_data: lms_learning_path,
              default_lms_image: existing_learning_path.default_image_config
            )
            existing_learning_path.save(validate: false)
            create_path_skills(existing_learning_path, account_id)
          else
            create_from_360(lms_learning_path, account_id)
          end
        end

        def create_path_skills(path, account_id)
          path.lms_data['skillIds'].each do |skill_id|
            LearningItemsSkill.create(
              learning_item: path,
              account_id:,
              skill: ::ThreeSixtyLearning::Skill.find_by(
                lms_id: skill_id,
                account_id:
              )
            )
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
