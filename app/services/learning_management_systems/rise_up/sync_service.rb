# frozen_string_literal: true

module LearningManagementSystems
  module RiseUp
    # import/sync methods for groups
    class SyncService < ApplicationService
      attr_accessor :account

      def initialize(account:)
        self.account = account
      end

      def call
        RiseUpSynchronizer.new(account).synchronize!
      end

      class RiseUpSynchronizer
        def initialize(account)
          # model is the account
          self.account = account
        end

        def synchronize!
          account.lms_client.courses.index.each do |moodle_course|
            ::RiseUp::Course.create(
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
