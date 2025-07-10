module LearningManagementSystems
  module ThreeSixtyLearning
    class UpdateSessionsAvailabilityService < ApplicationService
      # if we need to deal with offset
      attr_accessor :product, :account

      # background job
      def initialize(product_id)
        self.product = Product.find(product_id)
        self.account = product.account
        super()
      end

      def call
        product.available_sessions.each(&method(:update_session_availability))
      end

      protected

      def update_session_availability(session)
        return if session.is_a?(::ThreeSixtyLearning::PathSession)

        UpdateSeatsAvailabilityService.call(
          session
        )
      end
    end
  end
end
