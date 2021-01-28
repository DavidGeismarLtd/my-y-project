# frozen_string_literal: true

module Lms
  # import/sync methods for programs
  module Session
    extend ActiveSupport::Concern
    class_methods do
      def import_from_360
        LMS_CLIENT.retrieve_sessions
      end

      def create_or_update_from_360(lms_session)
        existing_sesssion = find_by_lms_id(lms_session._id)
        if existing_sesssion
          existing_sesssion.update_attribute('lms_data', lms_session)
        else
          create_from_360(lms_session)
        end
      end

      def create_from_360(lms_session)
        create!(
          lms_data: lms_session,
          program_id: ::Program.find_by_lms_id(lms_session.programTemplate)&.id
        )
      end

      def find_by_lms_id(lms_session_id)
        where(
          'lms_data @> ?',
          { _id: lms_session_id }.to_json
        ).first
      end

      def associate_groups
        ::Group.all.each do |group|
          lms_sessions = LMS_CLIENT.retrieve_group_program_sessions(
            group.lms_data['_id']
          )
          lms_sessions.each do |session|
            app_session = find_by_lms_id(session._id)
            app_session.group = group
            app_session.save!
          end
        end
      end
    end
  end
end
