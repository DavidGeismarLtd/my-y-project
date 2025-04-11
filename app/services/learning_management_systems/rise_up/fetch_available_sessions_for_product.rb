module LearningManagementSystems
  module RiseUp
    class FetchAvailableSessionsForProduct < ApplicationService
      attr_accessor :product, :sessions_selection_mode, :learning_item, :account

      # returns user
      def initialize(product:)
        self.product = product
        self.sessions_selection_mode = product.sessions_selection_mode
        self.learning_item = product.learning_item
        self.account = product.account
        super()
      end

      def call
        case sessions_selection_mode
        when 'automatic_next_earliest_future_start_date', 'display_sessions_with_future_start_date'
          learning_item.send(session_method).future_start_date.order_by_start_date_asc.available_seats
        when 'display_sessions_with_future_end_date'
          learning_item.send(session_method).future_end_date.order_by_start_date_asc.available_seats
        when 'custom'
          product.send(session_method).order_by_start_date_asc.available_seats
        else
          []
        end
      end

      private

      def session_method
        if account.rise_up_session_mode.pluralize == 'sessions'
          'sessions'
        elsif account.rise_up_session_mode.pluralize == 'session_groups'
          'rise_up_session_groups'
        end
      end
    end
  end
end
