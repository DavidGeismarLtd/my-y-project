module LearningManagementSystems
  module CanvasInstructure
    class SyncService < ApplicationService
      attr_accessor :account

      REMOTE_RESOURCES = %w[
        canvas_instructure/course
        canvas_instructure/group
      ].freeze

      def initialize(account:)
        self.account = account
      end

      def call
        REMOTE_RESOURCES.each do |resource|
          puts "----------------------------------synchronizing \#{resource}-------------------------------------------------------"
          Synchronizer.new(account, resource).synchronize!
          puts "----------------------------------finished sync \#{resource}-------------------------------------------------------"
        end
      end

      class Synchronizer
        attr_accessor :account, :lms_client, :resource_name

        def initialize(account, resource_name)
          # model is the account
          self.account = account
          self.lms_client = account.lms_client
          self.resource_name = resource_name
        end

        def synchronize!
          account.lms_client.send("retrieve_#{pluralized_resource}").each do |course|
            upsert_resource(course)
            # for each course retrieve modules and create them
          end

          # account.lms_client.retrieve_courses.each do |course|
          #   upsert_resource(course)
          #   # for each course retrieve modules and create them
          # end
          # account.lms_client.retrieve_groups.each do |group|
          #   upsert_resource(group)
          # end
          # your sync logic goes here
        end

        def pluralized_resource
          resource_name.gsub('canvas_instructure/', '').pluralize
        end

        def upsert_resource(lms_resource)
          resource_name
            .classify
            .constantize
            .upsert_from_canvas_instructure(
              lms_resource,
              account
            )
        end
      end
    end
  end
end
