# frozen_string_literal: true

module LearningManagementSystems
  module Moodle
    # import/sync methods for groups
    class SyncService < ApplicationService
      attr_accessor :account

      def initialize(account:)
        self.account = account
      end

      def call
        last_lms_sync_date = Time.now
        MoodleSynchronizer.new(account).synchronize!
        account.update(last_lms_sync_date:, lms_sync_status: 'completed')
      end

      class MoodleSynchronizer
        attr_accessor :account

        def initialize(account)
          # model is the account
          self.account = account
        end

        # tool_tenant_get_tenants
        # tool_tenant_allocate_user
        def synchronize!
          account.lms_client.courses.index.each do |moodle_course|
            ::Moodle::UpsertCourseJob.perform_later(moodle_course, account.id)
          end

          create_tenants if account.sync_moodle_tenant

          # account.lms_client.groups.index.each do |moodle_group|
          #   ::Moodle::Group.upsert_from_moodle(moodle_group, account)
          # end
        end

        def create_tenants
          account.lms_client.tenants.index.each do |moodle_tenant|
            ::Moodle::Tenant.upsert_from_moodle(moodle_tenant, account)
          end
        end
      end
    end
  end
end
