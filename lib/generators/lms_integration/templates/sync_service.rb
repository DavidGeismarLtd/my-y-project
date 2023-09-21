module LearningManagementSystems
  module <%= @lms_name.camelize %>
    class SyncService < ApplicationService
      attr_accessor :account

      REMOTE_RESOURCES = %w[
       <%= resources.map { |r| "#{name}/#{r.singularize}" }.join("\n        ") %>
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
         # your sync logic goes here
        end
      end
    end
  end
end