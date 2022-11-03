module Organizations
  module Rows
    class ProgramPresenter
      attr_accessor(
        :learning_item,
        :form,
        :collaborator,
        :product,
        :credit_count,
        :organization,
        :show_enroll_button
      )

      def initialize(learning_item:, form:, collaborator:, product:, credit_count:, organization:, show_enroll_button:)
        self.learning_item = learning_item
        self.form = form
        self.collaborator = collaborator
        self.product = product
        self.credit_count = credit_count
        self.organization = organization
        self.show_enroll_button = show_enroll_button
      end

      def tr_class
        'cursor-pointer'
      end

      def check_box_value
        "#{learning_item.open_for_registrations_session.to_global_id}-#{product.id}"
      end

      def can_be_selected?
        form &&
          organization.can_spend_on_product(product, credit_count) &&
          learning_item&.sessions_with_future_end_date.present?
      end

      def tr_data_attributes
        return {} unless product&.program

        {
          controller: 'expand expand-sessions',
          expand_sessions_product_id_value: product.id,
          expand_sessions_program_id_value: learning_item.id,
          expand_session_sessions_loaded_value: false,
          expand_sessions_organization_id_value: organization.id,
          expand_sessions_button_type_value: row_button_type,
          expand_sessions_show_enroll_button_value: show_enroll_button,
          expand_elements_to_expand_selector_value: ".sessions-for-program-#{learning_item.id}",
          expand_active_class_value: 'fa-rotate-90',
          expand_active_elements_selector_value: ".sessions-caret-#{learning_item.id}",
          action: 'click->expand#expand click->expand-sessions#fetchSessionsRows toggle_all@window->expand#toggle'
        }
      end

      def row_button_type
        # si credit/or budget -> enroll_button
        # else buy_credits button
        return 'enroll_button' if organization.can_spend_on_product(product)

        return 'buy_credit' if organization.management_mode_buy?
      end
    end
  end
end
