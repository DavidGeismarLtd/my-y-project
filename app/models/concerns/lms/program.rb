# frozen_string_literal: true

require 'open-uri'
module Lms
  # import/sync methods for programs
  module Program
    BASE_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    extend ActiveSupport::Concern
    include Resource

    def default_image_config
      dimensions = default_image_dimensions
      return unless dimensions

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
        ActsAsTenant.current_tenant = tenant(account_id) if account_id
        @imported_programs = ActsAsTenant.current_tenant
                                         .lms_client
                                         .program_templates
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
          yunoo_title: lms_program.name,
          lms_title: lms_program.name,
          description: sanitize_description(lms_program.description),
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

          ::CoursesProgram.create(
            position: index,
            yunoo_title: course.name,
            course_id: course.id,
            program_id: program.id
          )
        end
      end

      def create_programs_skills(program)
        program.lms_data['skills'].each do |skill_id|
          ProgramsSkill.create(
            program: program,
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
        # TO DO some elements are not course be aware
        lms_course_from_program__ids = program.elements.map { |element| element['_id'] }.compact
        courses_program_course_lms_ids = program.courses.map(&:_id)

        courses_program_to_destroy_course__ids = courses_program_course_lms_ids - lms_course_from_program__ids

        if courses_program_to_destroy_course__ids.present?
          binding.pry
          courses_programs_to_destroy = CoursesProgram
                                        .joins(:course)
                                        .where(program_id: 10)
                                        .where(
                                          "courses.lms_data->>'_id' ?| array[:ids]",
                                          %w[604541c85bbec2473a962eeb 603d763a28dc3c2ae051ed2a]
                                        )
          courses_programs_to_destroy.destroy_all
        end
      end
    end
  end
end
