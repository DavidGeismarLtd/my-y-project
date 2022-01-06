module ProgramSupport
  module SessionSupport
    extend ActiveSupport::Concern
    def open_for_registrations_session
      @open_for_registrations_session ||=
        case session_subscription_mode.to_sym
        when :sliding
          session_with_earliest_future_start_date&.first
        when :unique, :selectable
          session_with_earliest_future_end_date&.first
        end
    end

    def open_for_registrations_sessions
      @open_for_registrations_sessions ||=
        case session_subscription_mode.to_sym
        when :sliding
          session_with_earliest_future_start_date.to_a
        when :unique
          session_with_earliest_future_end_date.to_a
        when :selectable
          sessions_with_future_end_date.includes(:products)
        end
    end

    def has_direct_product_or_future_sessions_with_product?
      case session_subscription_mode.to_sym
      when :sliding, :unique
        has_direct_product_with_open_for_registration_session?
      when :selectable
        has_direct_product_with_open_for_registration_session? ||
          has_future_sessions_with_product?
      end
    end

    def has_direct_product_with_open_for_registration_session?
      products.last.present? &&
        open_for_registrations_session.present?
    end

    def has_future_sessions_with_product?
      @future_sessions_with_product ||=
        case session_subscription_mode.to_sym
        when :sliding
          sessions_with_future_start_date.joins(:products).present?
        when :unique, :selectable
          sessions_with_future_end_date.joins(:products).present?
        end
    end
  end
end
