module ProgramSupport
  module SessionSupport
    extend ActiveSupport::Concern
    def open_for_registrations_session
      @open_for_registrations_session ||=
        case session_subscription_mode.to_sym
        when :unique, :selectable
          session_with_earliest_future_end_date&.first
        end
    end

    def open_for_registrations_sessions
      @open_for_registrations_sessions ||=
        case session_subscription_mode.to_sym
        when :unique
          session_with_earliest_future_end_date.to_a
        when :selectable
          sessions_with_future_end_date.includes(:products)
        end
    end
  end
end
