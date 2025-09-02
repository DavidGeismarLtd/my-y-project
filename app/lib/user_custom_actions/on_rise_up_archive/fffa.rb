# we must scope intentionnally here because those are run in background jobs
module UserCustomActions
  module OnRiseUpArchive
    class Fffa < ApplicationService
      CUSTOM_FIELD_NAME = 'Club d\'affiliation'.freeze
      def initialize(lms_user_id, account)
        @lms_user_id = @lms_user_id
        @account = account
      end

      def call
        Rails.logger.info("Archiving collaborator with LMS ID #{@lms_user_id} in account #{@account.id}")
        @account.collaborators.where(lms_id: @lms_user_id).update_all(lifecycle: 'archived')
      end
    end
  end
end