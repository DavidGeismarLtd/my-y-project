# we must scope intentionnally here because those are run in background jobs
module UserCustomActions
  module OnRiseUpArchive
    class Fffa < ApplicationService
      CUSTOM_FIELD_NAME = 'Club d\'affiliation'.freeze
      def initialize(lms_user, account)
        @lms_user = lms_user
        @account = account
      end

      def call
        @account.collaborators.where(lms_id: @lms_user.id).update_all(lifecycle: 'archived')
      end
    end
  end
end