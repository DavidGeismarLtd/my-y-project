# I stop using attr_accessor because
# You don’t need external write access
# You want to enforce immutability post-initialization
# we are not organization_id Exposing it publicly
# we dont want to Reassigning it after initialization


module Users
  module Webhooks
    module OnRiseUpArchive
      class CustomActionRunnerService < ApplicationService
        EXPECTED_ACCOUNTS = %w[fffa].freeze
        attr_reader :lms_user, :account

        def initialize(lms_user_id, account)
          @lms_user_id = lms_user_id
          @account = account
        end


        # parameterize.underscore.camelize handles unexpected characters and formatting
        # safe_constantize avoids raising if the class doesn't exist
        def call
          Rails.logger.info "In CustomActionRunnerService OnRiseUpArchive Webhooks Users call for account: #{@account.name}"
          class_name = "UserCustomActions::OnRiseUpArchive::#{@account.name.parameterize.underscore.camelize}"
          klass = class_name.safe_constantize
          if klass
            klass.call(@lms_user_id, @account)
          elsif EXPECTED_ACCOUNTS.include?(@account.name.parameterize.underscore)
            Rails.logger.info("No custom after_commit action defined for expected account: #{@account.name}")
          end
        end
      end
    end
  end
end