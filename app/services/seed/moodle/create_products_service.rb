module Seed
  module Moodle
    class CreateProductsService < ApplicationService
      attr_accessor :account

      def initialize(account:)
        self.account = account
      end

      def call
        # Create products for moodle course
        # in different states :
        # publication_status published, draft
        # checkout_type free, one_time_payment, subscription
      end
    end
  end
end
