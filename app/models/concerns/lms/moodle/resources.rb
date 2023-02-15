# frozen_string_literal: true

module Lms
  module Moodle
    # import/sync methods for groups
    module Resources
      REMOTE_RESOURCES = %w[
        moodle/course
      ].freeze

      def synchronise_moodle_remote_resources_with_transaction!
        ActiveRecord::Base.transaction do
          synchronise_moodle_remote_resources!
        end
      end

      protected

      def synchronise_moodle_remote_resources!
        # REMOTE_RESOURCES.each do |resource|
        # puts "----------------------------------syncrhonizing #{resource}-------------------------------------------------------"
        MoodleSynchronizer.new(self).synchronize!
        # puts "----------------------------------finished sync #{resource}-------------------------------------------------------"
        # end
      end

      class MoodleSynchronizer
        def initialize(account)
          # model is the account
          self.account = account
        end

        def synchronize!
          account.moodle_client.courses.index.each do |moodle_course|
            ::Moodle::Course.create!(
              lms_data: moodle_course,
              lms_id: moodle_course['id'],
              yunoo_title: moodle_course['displayname'],
              account:
            )
          end
        end

        attr_accessor :account
      end
    end
  end
end
