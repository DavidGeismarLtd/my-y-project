# frozen_string_literal: true

module Lms
  # import/sync methods for programs
  module Resource
    extend ActiveSupport::Concern
    class_methods do
      def tenant(account_id)
        return Account.find(account_id) if account_id

        ActsAsTenant.current_tenant
      end

      def learning_company_id
        ActsAsTenant
          .current_tenant
          .global_config
          .learning_company_id
      end
    end
  end
end
