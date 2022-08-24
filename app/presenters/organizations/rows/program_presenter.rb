module Organizations
  module Rows
    class ProgramPresenter
      attr_accessor(
        :learning_item,
        :form,
        :collaborator,
        :product,
        :credit_count,
        :button_type
      )

      def initialize(learning_item:, form:, collaborator:, product:, credit_count:, button_type:)
        self.learning_item = learning_item
        self.form = form
        self.collaborator = collaborator
        self.product = product
        self.credit_count = credit_count
        self.button_type = button_type
      end

      def tr_class
        return 'cursor-pointer' if product.should_display_session?
      end

      def check_box_value
        "#{learning_item.open_for_registrations_session.to_global_id}-#{product.id}"
      end

      def tr_data_attributes
        return {} unless product.should_display_session?

        {
          controller: 'expand',
          expand_elements_to_expand_selector_value: ".sessions-for-program-#{learning_item.id}",
          expand_active_class_value: 'fa-rotate-90',
          expand_active_elements_selector_value: ".sessions-caret-#{learning_item.id}",
          action: 'click->expand#expand toggle_all@window->expand#toggle'
        }
      end
    end
  end
end
