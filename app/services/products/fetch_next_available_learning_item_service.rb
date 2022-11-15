module Products
  class FetchNextAvailableLearningItemService
    attr_accessor :product

    def initialize(product)
      self.product = product
    end

    def call; end

    private

    def find
      case product.learning_item_type
      when 'Program'
        next_open_for_registrations_session&.to_global_id&.to_s
      when 'Path'
        available_path_sessions.first.to_global_id.to_s
      when 'Group'
        group.to_global_id.to_s
      end
    end

    def available_sessions
      case sessions_selection_mode
      when 'automatic_earliest_start_date_with_future_end_date'
        program.sessions.future_end_date.ordered_by_start_date.available_seats
      when 'automatic_next_earliest_future_start_date'
        program.sessions.future_start_date.ordered_by_start_date.available_seats
      when 'display_sessions_with_future_end_date'
        program.sessions.future_end_date.ordered_by_start_date.available_seats
      when 'display_sessions_with_future_start_date'
        program.sessions.future_start_date.ordered_by_start_date.available_seats
      when 'custom'
        sessions.ordered_by_start_date.available_seats
      else
        program.sessions.future_end_date.ordered_by_start_date.available_seats
      end
    end

    def available_path_sessions
      case sessions_selection_mode
      when 'automatic_earliest_start_date_with_future_end_date'
        path.path_sessions.future_end_date.ordered_by_start_date
      when 'automatic_next_earliest_future_start_date'
        path.sessions.future_start_date.ordered_by_start_date
      when 'display_sessions_with_future_end_date'
        path.sessions.future_end_date.ordered_by_start_date
      when 'display_sessions_with_future_start_date'
        path.sessions.future_start_date.ordered_by_start_date
      when 'custom'
        path_sessions.ordered_by_start_date
      else
        path.path_sessions.future_end_date.ordered_by_start_date
      end
    end
  end
end
