module ProgramSupport
  module SessionSupport
    extend ActiveSupport::Concern
    def next_open_for_registrations_session
      @next_open_for_registrations_session ||= available_sessions&.first
    end

    def open_for_registrations_sessions
      @open_for_registrations_sessions ||= available_sessions
    end
  end
end
