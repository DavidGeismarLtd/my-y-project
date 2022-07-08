module Registrations
  class FullyBookedSessionError < StandardError
    attr_accessor :registration

    def initialize(msg = 'session is fully booked', registration:)
      @registration = registration
      super(msg)
    end
  end
end
