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
      registration.mark_as_closed! if remove_user_from_session(registration)
    end

    def remove_user_from_session(_registration)
      # TODO, call 360 API to remove user from group
      true
    end
  end
end
