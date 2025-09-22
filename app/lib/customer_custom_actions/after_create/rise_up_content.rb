# app/services/customer_custom_actions/after_create/fffa.rb
module CustomerCustomActions
  module AfterCreate
    class RiseUpContent < ApplicationService
      HUBSPOT_EVENTS_ENDPOINT = "https://api.hubapi.com/events/v3/send"

      def initialize(customer)
        @customer = customer
        @account  = customer.account
        @lms_client = @account.lms_client

        Rails.logger.info("Initializing RiseUpContent for customer #{@customer.id} in account #{@account.id} #{@account.name}")
        # Configure hubspot client (if you also need hubspot-api-client later)
        Hubspot.configure do |config|
          config.access_token = ENV["RISE_UP_CONTENT_HUBSPOT_PRIVATE_APP_TOKEN"] 
        end

        @token = ENV["RISE_UP_CONTENT_HUBSPOT_PRIVATE_APP_TOKEN"]
      end

      def call
        return if @customer.email.blank?
        Rails.logger.info("Sending custom event for customer #{@customer.id} in account #{@account.id} #{@account.name}")
        send_custom_event(
          event_name: "new_visitor_content_marketplace",
          email: @customer.email
        )
      end

      private

      def send_custom_event(event_name:, email:, properties: {}, occurred_at: Time.current)
        uri = URI.parse(HUBSPOT_EVENTS_ENDPOINT)
        Rails.logger.info("Sending custom event #{event_name} for #{email} in account #{@account.id} #{@account.name}")
        uri.query = URI.encode_www_form(
          en: event_name,
          email: email
        )

        req = Net::HTTP::Post.new(uri)
        req["Authorization"] = "Bearer #{@token}"
        req["Content-Type"]  = "application/json"

        body = {}
        body["properties"] = properties if properties.present?
        body["occurredAt"] = (occurred_at.to_f * 1000).to_i # ms since epoch

        req.body = body.to_json

        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true
        response = http.request(req)
        Rails.logger.info("Response for custom event #{event_name} for #{email} in account #{@account.id} #{@account.name}: #{response.body}")
        unless response.is_a?(Net::HTTPSuccess)
          Rails.logger.error(
            "[HubSpot] Failed to send event #{event_name} for #{email}: " \
            "#{response.code} #{response.body}"
          )
        end

        response
      end
    end
  end
end
