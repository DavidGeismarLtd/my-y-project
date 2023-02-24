# frozen_string_literal: true

module LearningManagementSystems
  module Moodle
    # import/sync methods for groups
    class SyncService < ApplicationService
      attr_accessor :account

      REMOTE_RESOURCES = %w[
        moodle/course
      ].freeze
      def initialize(account:)
        self.account = account
      end

      def call
        MoodleSynchronizer.new(account).synchronize!
      end

      class MoodleSynchronizer
        def initialize(account)
          # model is the account
          self.account = account
        end

        def synchronize!
          account.lms_client.courses.index.each do |moodle_course|
            ::Moodle::Course.create(
              lms_data: moodle_course,
              lms_id: moodle_course['id'],
              yunoo_title: moodle_course['displayname'],
              start_date: moodle_course['startdate'],
              end_date: moodle_course['enddate'],
              account:
            )
          end
        end

        attr_accessor :account
      end
    end
  end
end
