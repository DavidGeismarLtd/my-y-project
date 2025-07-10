module LearningManagementSystems
  module ThreeSixtyLearning
    class ArchiveResourcesService < ApplicationService
      attr_accessor :account, :plural_resource_name, :remote_data

      def initialize(account:, plural_resource_name:, remote_data:)
        self.account = account
        self.plural_resource_name = plural_resource_name
        self.remote_data = remote_data
        super()
      end

      def call
        resources_absent_from_lms.update_all(lifecycle: 'archived')
      end

      private

      def resources_absent_from_lms
        account.send(
          plural_resource_name
        ).where.not(
          lms_id: remote_data_ids
        )
      end

      def remote_data_ids
        attr_id = plural_resource_name == 'three_sixty_learning_path_sessions' ? :sessionId : :_id
        remote_data.map do |element|
          element.send(attr_id)
        end
      end
    end
  end
end
