# I stop using attr_accessor because
# You don’t need external write access
# You want to enforce immutability post-initialization
# we are not organization_id Exposing it publicly
# we dont want to Reassigning it after initialization


module Organizations
  module AfterCommit
    class CustomActionRunnerService < ApplicationService
      EXPECTED_ACCOUNTS = %w[fffa].freeze
      attr_reader :organization_id

      def initialize(organization_id)
        @organization_id = organization_id
      end


      # parameterize.underscore.camelize handles unexpected characters and formatting
      # safe_constantize avoids raising if the class doesn't exist
      def call
        organization = Organization.find_by(id: @organization_id)
        # why do we check for organization&.account?
        # Cause the job to fail
        # Trigger Sentry
        # Add noise to your logs

        return unless organization&.account

        account = organization.account
        class_name = "OrganizationCustomActions::AfterCreate::#{account.name.parameterize.underscore.camelize}"
        klass = class_name.safe_constantize

        if klass
          klass.new(organization).call
        elsif EXPECTED_ACCOUNTS.include?(account.name.parameterize.underscore)
          Rails.logger.info("No custom after_commit action defined for expected account: #{account.name}")
        end
      end
    end
  end
end