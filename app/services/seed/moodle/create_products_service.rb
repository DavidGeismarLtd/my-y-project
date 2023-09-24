module Seed
  module Moodle
    class CreateProductsService < ::Seed::CreateProductsService
      private

      def supported_session_selection_modes
        [nil]
      end

      def learning_item_seed
        [course]
      end

      def course
        @course ||= account.moodle_courses.find_by(lms_id: '4')
      end
    end
  end
end
