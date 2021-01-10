# frozen_string_literal: true

module Lms
  # import/sync methods for programs
  module Program
    extend ActiveSupport::Concern
    class_methods do
      def import_from_360
        LMS_CLIENT.get_templates
      end

      def create_or_update_from_360(lms_program)
        existing_zed_program = find_by_lms_id(lms_program['_id'])
        if existing_zed_program
          existing_zed_program.update_attribute('lms_data', lms_program)
        else
          new(
            title: lms_program['name'],
            lms_data: lms_program,
            author_id: Author.find_by_email(
              lms_program['author']
            )&.id || Author.new(
              email: lms_program['author']
            ).save(validate: false)
          ).save!(context: :import)
        end
      end

      def find_by_lms_group_id(lms_group_id)
        lms_program_session = LMS_CLIENT.get_group_programs(lms_group_id).first
        return unless lms_program_session

        find_by_lms_id(lms_program_session['programTemplate'])
      end

      def find_by_lms_id(lms_program_id)
        where(
          'lms_data @> ?',
          { _id: lms_program_id }.to_json
        ).first
      end
    end
  end
end
