module Seed
  module  <%= name.camelize %>
    class CreateProductsService < ::Seed::CreateProductsService

      private
      
      def supported_session_selection_modes
        [nil]
      end

      def learning_item_seed
        [
          # INSERT_LEARNING_ITEM_SEED
        ]
      end
      
      # INSERT_LEARNING_ITEM_SEED_METHOD
    end
  end
end
