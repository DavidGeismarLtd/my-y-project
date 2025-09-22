module Customers
  module CustomActionsCallbacks
    extend ActiveSupport::Concern
    EXPECTED_ACCOUNTS = %w[rise_up_content].freeze

    included do
      after_commit :perform_custom_actions

      def perform_custom_actions
        Rails.logger.info("Performing custom actions for customer #{id} in account #{account.id} #{account.name}")
        Rails.logger.info("Account name parameterized: #{account.name.parameterize.underscore}")
        if EXPECTED_ACCOUNTS.include?(account.name.parameterize.underscore)
          Customers::AfterCommit::CustomActionJob.perform_later(id)
        end
      end
    end 
  end
end
