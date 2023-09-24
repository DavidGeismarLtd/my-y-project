module Seed
  module RiseUp
    class CreateProductsService < ::Seed::CreateProductsService
      private

      def supported_session_selection_modes
        Product.sessions_selection_modes.keys << nil
      end

      def learning_item_seed
        [group, training_with_session_groups, training_without_session_groups]
      end

      def group
        @group ||= account.rise_up_groups.first
      end

      def training_without_session_groups
        @training_without_session_groups ||= account.rise_up_trainings.left_outer_joins(:session_groups).where(session_groups: { id: nil }).first
      end

      def training_with_session_groups
        @training_with_session_groups ||= account.rise_up_trainings.joins(:session_groups).first
      end
    end
  end
end
