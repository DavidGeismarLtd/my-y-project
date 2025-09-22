module Customers
  module CustomActionsCallbacks
    extend ActiveSupport::Concern
    EXPECTED_ACCOUNTS = %w[rise_up_content].freeze

    included do
      after_commit :perform_custom_actions

      def perform_custom_actions
        if EXPECTED_ACCOUNTS.include?(account.name.parameterize.underscore)
          Customers::AfterCommit::CustomActionJob.perform_later(id)
        end
      end
    end 
  end
end
