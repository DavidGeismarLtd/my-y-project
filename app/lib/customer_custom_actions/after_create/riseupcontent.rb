# app/services/customer_custom_actions/after_create/riseupcontent.rb
module CustomerCustomActions
  module AfterCreate
    class Riseupcontent < ApplicationService
      def initialize(customer)
        @customer   = customer
        @account    = customer.account
        @lms_client = @account.lms_client

        Rails.logger.info("Initializing RiseUpContent for customer #{@customer.id} in account #{@account.id} #{@account.name}")

        @hubspot_client = Hubspot::Client.new(
          access_token: ENV.fetch("RISE_UP_CONTENT_HUBSPOT_PRIVATE_APP_TOKEN")
        )
      end

      def call
        return if @customer.email.blank?

        Rails.logger.info("Sending custom event for customer #{@customer.id} in account #{@account.id} #{@account.name}")

        send_custom_event(
          event_name:  "pe4913408_new_visitor_content_marketplace", # ⚠️ use INTERNAL name (e.g., 'pe<portalId>_event_name')
          email:       @customer.email,
          properties:  {},
          occurred_at: Time.current
        )
      end

      private

      # Uses the HubSpot Events API v3 /events/v3/send endpoint
      # Documentation: https://developers.hubspot.com/docs/api-reference/events-send-event-completions-v3/guide
      def send_custom_event(event_name:, email:, properties: {}, occurred_at: Time.current)
        Rails.logger.info("Sending custom event #{event_name} for #{email} in account #{@account.id} #{@account.name}")

        # Build the request body according to HubSpot Events API v3 specification
        request_body = {
          eventName: event_name,
          email: email,
          occurredAt: occurred_at.iso8601,
          properties: properties.present? ? properties.transform_values { |v| v.nil? ? "" : v.to_s } : {}
        }

        # Use the api_request method to call the /events/v3/send endpoint
        response = @hubspot_client.api_request(
          method: "POST",
          path: "/events/v3/send",
          body: request_body,
          default_json: true
        )

        if response.code.to_i.between?(200, 299)
          Rails.logger.info("HubSpot send-event completed successfully status=#{response.code}")
          true
        else
          Rails.logger.error("[HubSpot] Failed to send event #{event_name} for #{email}: #{response.code} #{response.body}")
          false
        end
      rescue StandardError => e
        Rails.logger.error("[HubSpot] Unexpected error sending event #{event_name} for #{email}: #{e.class} - #{e.message}")
        Sentry.capture_exception(e)
        false
      end
    end
  end
end
