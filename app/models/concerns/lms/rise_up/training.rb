# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for programs
    module Training
      extend ActiveSupport::Concern
      # include ImageProcessingSupport
      #
      # def retrieve_from_lms
      #   account
      #     .lms_client
      #     .get_template(_id)
      # end

      class_methods do
        def create_or_update_from_rise_up(lms_training, account_id)
          existing_training = find_by(
            lms_id: lms_training.id,
            account_id:
          )
          if existing_training
            existing_training.assign_attributes(
              # lms_name: lms_training.name,
              lms_data: lms_training
              # default_lms_image: existing_training.default_image_config
            )
            existing_training.save(validate: false)
            # create_courses_program(existing_training, account_id)
            # create_programs_skills(existing_training, account_id)
          else
            create_from_rise_up(lms_training, account_id)
          end
        end

        def create_from_rise_up(lms_training, account_id)
          training = new(
            lms_id: lms_training.id,
            lms_name: lms_training.title,
            lms_data: lms_training,
            # author_id: find_or_create_author(lms_training, account_id)&.id,
            account_id:
          )
          # program.default_lms_image = program.default_image_config
          training.save!(context: :import)
          # create_courses_program(program, account_id)
          # create_programs_skills(program, account_id)
        end

        # def create_courses_program(program, account_id)
        #   destroy_diff_courses_program(program)
        #   program.elements.each_with_index do |element, index|
        #     next unless element['type'] == 'course'
        #
        #     course = ::ThreeSixtyLearning::Course.find_by(
        #       lms_id: element['_id'],
        #       account_id:
        #     )
        #     next unless course
        #
        #     existing_course_program = ::ThreeSixtyLearning::CoursesProgram.find_by(
        #       course_id: course.id,
        #       program_id: program.id
        #     )
        #     if existing_course_program
        #       existing_course_program.update(position: index)
        #       next
        #     end
        #     ::ThreeSixtyLearning::CoursesProgram.create(
        #       position: index,
        #       course_id: course.id,
        #       program_id: program.id,
        #       account_id:
        #     )
        #   end
        # end

        # def create_programs_skills(program, account_id)
        #   program.lms_data['skills'].each do |skill_id|
        #     LearningItemsSkill.create(
        #       learning_item: program,
        #       account_id:,
        #       skill: ::ThreeSixtyLearning::Skill.find_by(
        #         lms_id: skill_id,
        #         account_id:
        #       )
        #     )
        #   end
        # end

        # def find_or_create_author(lms_training, account_id)
        #   author = Author.find_by_email(lms_training.author)
        #   return author if author
        #
        #   Author.new(email: lms_training.author, account_id:).tap do |a|
        #     a.save(validate: false)
        #   end
        # end

        # def find_by_lms_group_id(lms_group_id)
        #   lms_training_session = ActsAsTenant.current_tenant.lms_client.retrieve_group_program_sessions(lms_group_id).first
        #   return unless lms_training_session
        #
        #   find_by_lms_id(lms_training_session.programTemplate)
        # end

        # def sanitize_description(lms_description)
        #   ActionView::Base.full_sanitizer.sanitize(lms_description)
        # end

        # private

        # def destroy_diff_courses_program(program)
        #   course_ids = courses_program_to_destroy_course__ids(program)
        #   return unless course_ids.present?
        #
        #   ::CoursesProgram
        #     .find_by_program_and_course_ids(program.id, course_ids)
        #     .destroy_all
        # end
        #
        # def courses_program_to_destroy_course__ids(program)
        #   program.courses.map(&:_id) - lms_course_from_program__ids(program)
        # end
        #
        # def lms_course_from_program__ids(program)
        #   program.elements.map do |element|
        #     element['_id'] if element['type'] == 'course'
        #   end.compact
        # end
      end
    end
  end
end
