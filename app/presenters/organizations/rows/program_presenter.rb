module Organizations
  module Rows
    class ProgramPresenter
      def initialize(learning_item:, form:, collaborator:, product:, credit_count:, enroll_button:, free:, button_type:)
        @learning_item = learning_item
        @form = form
        @collaborator = collaborator
        @product = product
        @credit_count = credit_count
        @enroll_button = enroll_button
        @button_type = button_type
        @free = free
      end

      def tr_class
        return 'cursor-pointer' if @product.should_display_session?
      end

      def check_box_value
        "#{@learning_item.open_for_registrations_session.to_global_id}-#{@product.id}"
      end

      def tr_data_attributes
        return {} unless @product.should_display_session?

        {
          controller: 'expand',
          expand_elements_to_expand_selector_value: ".sessions-for-program-#{@learning_item.id}",
          expand_active_class_value: 'fa-rotate-90',
          expand_active_elements_selector_value: ".sessions-caret-#{@learning_item.id}",
          action: 'click->expand#expand toggle_all@window->expand#toggle'
        }
      end
    end
  end
end
