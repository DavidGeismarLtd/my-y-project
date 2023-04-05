module LearningManagementSystems
  module RiseUp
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
        binding.pry
        sessions_to_update.each(&method(:update_session_availability))
      end

      protected

      def sessions_to_update
        if product.sessions_selection_mode_custom? && product.rise_up_session_groups.present?
          return product.rise_up_session_groups
        end

        return product.rise_up_training.sessions.future_end_date if product&.rise_up_training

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
