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
  end
end
