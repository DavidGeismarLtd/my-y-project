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
          event_name:  "new_visitor_content_marketplace", # ⚠️ use INTERNAL name (e.g., 'pe<portalId>_event_name')
          email:       @customer.email,
          properties:  {},
          occurred_at: Time.current
        )
      end

      private

      # Uses official hubspot-api-client wrappers:
      # - Hubspot::Events::Send::BasicApi#call_send
      # - Hubspot::Events::Send::BehavioralEventHttpCompletionRequest
      def send_custom_event(event_name:, email:, properties: {}, occurred_at: Time.current)
        Rails.logger.info("Sending custom event #{event_name} for #{email} in account #{@account.id} #{@account.name}")

        # HubSpot model expects Hash<String, String> for properties — coerce defensively.
        props = properties.present? ? properties.transform_values { |v| v.nil? ? "" : v.to_s } : nil

        request = Hubspot::Events::Send::BehavioralEventHttpCompletionRequest.new(
          event_name:  event_name,
          email:       email,
          occurred_at: occurred_at,  # Time object; SDK serializes to occurredAt
          properties:  props
          # You can also pass uuid:, utk:, object_id: if you want de-dupe or identify differently
        )

        # call_send returns nil; _with_http_info gives status code & headers for logging
        _data, status, headers = @hubspot_client.events.send.basic_api.call_send_with_http_info(request)
        Rails.logger.info("HubSpot send-event completed status=#{status} request-id=#{headers['x-request-id']}")
        true
      rescue Hubspot::Events::Send::ApiError => e
        Rails.logger.error("[HubSpot] Failed to send event #{event_name} for #{email}: #{e.code} #{e.response_body}")
        false
      rescue StandardError => e
        Rails.logger.error("[HubSpot] Unexpected error sending event #{event_name} for #{email}: #{e.class} - #{e.message}")
        false
      end
    end
  end
end
