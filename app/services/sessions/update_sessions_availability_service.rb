module Sessions
  class UpdateSessionsAvailabilityService < ApplicationService
    # if we need to deal with offset
    attr_accessor :product

    # background job
    def initialize(product_id)
      self.product = Product.find(product_id)
      super()
    end

    def call
      sessions_to_update.each(&method(:update_session_availability))
    end

    protected

    def sessions_to_update
      return product.program.sessions.future_end_date if product&.program && !product.sessions_selection_mode_custom?

      return product.sessions if product.sessions.present?

      []
    end

    def update_session_availability(session)
      UpdateSeatsAvailabilityService.call(
        session
      )
    end
  end
end
