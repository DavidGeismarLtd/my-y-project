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
        sessions_to_update.each(&method(:update_session_availability))
      end

      protected

      def sessions_to_update
        return product.sessions if product.sessions_selection_mode_custom? && product.sessions.present?

        return product.learning_item.sessions.future_end_date if product&.program

        # if product&.rise_up_training
        # end

        []
      end

      def update_session_availability(session)
        UpdateSeatsAvailabilityService.call(
          session
        )
      end
    end
  end
end
