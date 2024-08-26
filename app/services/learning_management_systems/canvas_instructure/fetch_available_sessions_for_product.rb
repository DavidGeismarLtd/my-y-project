module LearningManagementSystems
  module CanvasInstructure
    class FetchAvailableSessionsForProduct < ApplicationService
      attr_accessor :product, :sessions_selection_mode, :learning_item

      # returns user
      def initialize(product:)
        self.product = product
        self.sessions_selection_mode = product.sessions_selection_mode
        self.learning_item = product.learning_item
        super()
      end

      def call
        case sessions_selection_mode
        when 'automatic_earliest_start_date_with_future_end_date'
          learning_item.canvas_instructure_sections.future_end_date.order_by_start_date_asc.available_seats
        when 'automatic_next_earliest_future_start_date', 'display_sessions_with_future_start_date'
          learning_item.canvas_instructure_sections.future_start_date.order_by_start_date_asc.available_seats
        when 'custom'
          product.canvas_instructure_sections.order_by_start_date_asc.available_seats
        when 'display_sessions_with_future_end_date'
          learning_item.canvas_instructure_sections.future_end_date.order_by_start_date_asc.available_seats
        else
          []
        end
      end
    end
  end
end
