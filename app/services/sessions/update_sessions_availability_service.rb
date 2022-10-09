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
      product.available_sessions.each(&method(:update_session_availability))
    end

    protected

    def update_session_availability(session)
      UpdateSeatsAvailabilityService.call(
        session
      )
    end
  end
end
