class CloseEndedRegistrationsService
  class << self
    def call
      open_ended_registrations = Registration.open.ended
      open_ended_registrations.each do |r|
        close(r)
      end
    end

    private

    def close(registration)
      registration.mark_as_closed! if registration.remove_user_from_session
    end
  end
end
