module Lms
  module Moodle
    module Course
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_moodle(lms_course, account)
          base_attributes = {
            lms_data: lms_course,
            lms_id: lms_course['id'],
            lms_name: lms_course['displayname'],
            account_id: account.id
          }

          # Find the existing course or initialize a new one
          course = find_by(lms_id: lms_course['id'], account_id: account.id) || new

          # Update or assign the attributes
          course.attributes = base_attributes

          # Save the course, use save! to mimic the behavior of create! and update! by raising an exception if the record is invalid
          course.save!

          # Return the course instance
          course
        end
      end
    end
  end
end
