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
      relevant_sessions.each(&method(:update_session_availability))
    end

    protected

    def relevant_sessions
      return product.sessions if product.sessions.present?

      return product.program.sessions_with_future_end_date if product.program

      []
    end

    def update_session_availability(session)
      UpdateSeatsAvailabilityService.call(
        session
      )
    end
  end
end
