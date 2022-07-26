# frozen_string_literal: true

require 'open-uri'
module Lms
  # import/sync methods for programs
  module Program
    BASE_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    class ExceededProcessableRemoteProgramsLimit < StandardError; end
    PROCESSABLE_REMOTE_PROGRAMS_LIMIT = 300
    extend ActiveSupport::Concern
    include Resource

    def default_image_config
      dimensions = default_image_dimensions
      return {} unless dimensions

      {
        url: default_image_url,
        width: dimensions[0],
        height: dimensions[1]
      }
    end

    def default_image_url
      "#{BASE_IMG_URL}/#{lms_data['_id']}?company=#{::Program.learning_company_id}"
    end

    def default_image_dimensions
      FastImage.size(default_image_url)
    end

    class_methods do
      def import_from_360(account_id = nil)
        return @remote_programs if @remote_programs.present?

        ActsAsTenant.current_tenant = tenant(account_id) if account_id
        @remote_programs = ActsAsTenant.current_tenant
                                       .lms_client
                                       .retrieve_programs
        if @remote_programs.count > PROCESSABLE_REMOTE_PROGRAMS_LIMIT
          raise ExceededProcessableRemoteProgramsLimit, "#{@remote_programs.count} programs received"
        end

        @remote_programs
      end

      def create_or_update_from_360(lms_program)
        existing_program = find_by_lms_id(lms_program._id)
        if existing_program
          existing_program.assign_attributes(
            lms_title: lms_program.name,
            lms_data: lms_program,
            default_lms_image: existing_program.default_image_config
          )
          existing_program.save(validate: false)
          create_courses_program(existing_program)
          create_programs_skills(existing_program)
        else
          create_from_360(lms_program)
        end
      end

      def create_from_360(lms_program)
        program = new(
          lms_title: lms_program.name,
          lms_data: lms_program,
          author_id: find_or_create_author(lms_program)&.id
        )
        program.default_lms_image = program.default_image_config
        program.save!(context: :import)
        create_courses_program(program)
        create_programs_skills(program)
      end

      def create_courses_program(program)
        destroy_diff_courses_program(program)
        program.elements.each_with_index do |element, index|
          next unless element['type'] == 'course'

          course = ::Course.find_by_lms_id(element['_id'])
          next unless course

          existing_course_program = ::CoursesProgram.find_by(
            course_id: course.id,
            program_id: program.id
          )
          if existing_course_program
            existing_course_program.update(position: index)
            next
          end
          ::CoursesProgram.create(
            position: index,
            course_id: course.id,
            program_id: program.id
          )
        end
      end

      def create_programs_skills(program)
        program.lms_data['skills'].each do |skill_id|
          LearningItemsSkill.create(
            learning_item: program,
            skill: ::Skill.find_by_lms_id(skill_id)
          )
        end
      end

      def find_or_create_author(lms_program)
        author = Author.find_by_email(lms_program.author)
        return author if author

        Author.new(email: lms_program.author).tap do |a|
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
        course_ids = courses_program_to_destroy_course__ids(program)
        if course_ids.present?
          ::CoursesProgram
            .find_by_program_and_course_ids(program.id, course_ids)
            .destroy_all
        end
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
