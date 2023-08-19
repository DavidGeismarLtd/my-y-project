# frozen_string_literal: true

require 'open-uri'
module Lms
  module ThreeSixtyLearning
    # import/sync methods for programs
    module Program
      extend ActiveSupport::Concern
      include ImageProcessingSupport

      def retrieve_from_lms
        account
          .lms_client
          .get_template(_id)
      end

      class_methods do
        def upsert_from_360(lms_program, account)
          existing_program = find_by(
            lms_id: lms_program._id,
            account_id: account.id
          )
          if existing_program
            existing_program.assign_attributes(
              lms_name: lms_program.name,
              lms_data: lms_program,
              default_lms_image: existing_program.default_image_config
            )
            existing_program.save(validate: false)
            puts "--------Creating courses program for existing program #{existing_program.id}----------"
            create_courses_program(existing_program, account.id)
            puts "--------Finished Creating courses program for existing program #{existing_program.id}----------"
            puts "--------Creating program skills for existing program #{existing_program.id}----------"
            create_programs_skills(existing_program, account.id)
            puts "--------Finished Creating skills program for existing program #{existing_program.id}----------"
          else
            create_from_360(lms_program, account.id)
          end
        end

        def create_from_360(lms_program, account_id)
          program = new(
            lms_id: lms_program._id,
            lms_name: lms_program.name,
            lms_data: lms_program,
            author_id: find_or_create_author(lms_program, account_id)&.id,
            account_id:
          )
          program.default_lms_image = program.default_image_config
          program.save!(context: :import)
          puts "--------Creating courses program for program #{lms_program._id}----------"
          create_courses_program(program, account_id)
          puts "--------Finished Creating courses program for program #{lms_program._id}----------"
          puts "--------Creating  program skills for program #{lms_program._id}----------"
          create_programs_skills(program, account_id)
          puts "-------- Finished Creating  program skills for program #{lms_program._id}----------"
        end

        # course are created beforehand
        # we just need to create a course program
        def create_courses_program(program, account_id)
          destroy_diff_courses_program(program)
          program.elements.each_with_index do |element, index|
            next unless element['type'] == 'course'

            course = ::ThreeSixtyLearning::Course.find_by(
              lms_id: element['_id'],
              account_id:
            )
            next unless course

            existing_course_program = ::ThreeSixtyLearning::CoursesProgram.find_by(
              course_id: course.id,
              program_id: program.id
            )
            if existing_course_program
              existing_course_program.update(position: index)
              next
            end
            ::ThreeSixtyLearning::CoursesProgram.create(
              position: index,
              course_id: course.id,
              program_id: program.id,
              account_id:
            )
          end
        end

        def create_programs_skills(program, account_id)
          program.lms_data['skills'].each do |skill_id|
            LearningItemsSkill.create(
              learning_item: program,
              account_id:,
              skill: ::Skill.find_by(
                lms_id: skill_id,
                account_id:
              )
            )
          end
        end

        def find_or_create_author(lms_program, account_id)
          author = Author.find_by_email(lms_program.author)
          return author if author

          Author.new(email: lms_program.author, account_id:).tap do |a|
            a.save(validate: false)
          end
        end

        def find_by_lms_group_id(lms_group_id)
          lms_program_session = ActsAsTenant.current_tenant.lms_client.retrieve_group_program_sessions(lms_group_id).first
          return unless lms_program_session

          find_by_lms_id(lms_program_session.programTemplate)
        end

        def sanitize_description(lms_description)
          ActionView::Base.full_sanitizer.sanitize(lms_description)
        end

        private

        def destroy_diff_courses_program(program)
          puts "--------destroying diff courses program for program #{program.lms_id}----------"
          course_ids = courses_program_to_destroy_course__ids(program)
          return unless course_ids.present?

          ::ThreeSixtyLearning::CoursesProgram
            .find_by_program_and_course_ids(program.id, course_ids)
            .destroy_all
          puts "--------finished destroying diff courses program for program #{program.lms_id}----------"
        end

        def courses_program_to_destroy_course__ids(program)
          program.courses.map(&:_id) - lms_course_from_program__ids(program)
        end

        def lms_course_from_program__ids(program)
          program.elements.map do |element|
            element['_id'] if element['type'] == 'course'
          end.compact
        end
      end
    end
  end
end
