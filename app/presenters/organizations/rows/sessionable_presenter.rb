# TODO: CHECK PATTERN DECORATOR VS PRESENTER in RAILS and in GENERAL
module Organizations
  module Rows
    class SessionablePresenter
      include Rails.application.routes.url_helpers
      attr_accessor(
        :sessionable,
        :form,
        :collaborator,
        :product,
        :credit_count,
        :organization,
        :show_enroll_button
      )

      def initialize(sessionable:, form:, collaborator:, product:, credit_count:, organization:, show_enroll_button:)
        self.sessionable = sessionable
        self.form = form
        self.collaborator = collaborator
        self.product = product
        self.credit_count = credit_count
        self.organization = organization
        self.show_enroll_button = show_enroll_button
      end

      def tr_class
        'cursor-pointer searchable'
      end

      def check_box_value
        "#{sessionable.open_for_registrations_session.to_global_id}-#{product.id}"
      end

      def can_be_selected?
        form &&
          organization.can_spend_on_product(product, credit_count) &&
          sessionable&.future_end_date_sessions.present?
      end

      def tr_data_attributes
        return {} unless sessionable.sessionable?

        {
          controller: 'expand remote-ui',
          remote_ui_url_value: sessionable_sessions_details_path(locale: I18n.locale),
          remote_uri_loaded_value: false,
          remote_ui_params_value: {
            product_id: product.id,
            learning_item_global_id: sessionable.to_global_id.to_s,
            organization_id: organization.id,
            button_type: row_button_type,
            show_enroll_button:,
            form: form.present?
          },
          # expand_elements_to_expand_selector_value: ".sessions-for-program-#{sessionable.id}",
          expand_active_class_value: 'fa-rotate-90',
          action: 'click->expand#expand click->remote-ui#fetchUI toggle_all@window->expand#toggle'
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
