module Organizations
  module CustomActionsCallbacks
    extend ActiveSupport::Concern
    EXPECTED_ACCOUNTS = %w[fffa].freeze

    included do
      after_commit :perform_custom_actions
      
      def perform_custom_actions
        Organizations::CustomActionJob.perform_later(id)
      end
    end 
  end
end
