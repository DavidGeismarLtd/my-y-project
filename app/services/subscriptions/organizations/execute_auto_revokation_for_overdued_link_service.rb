module Subscriptions
  module Organizations
    class ExecuteAutoRevokationForOverduedLinkService < ApplicationService
      attr_accessor :link

      def initialize(link:)
        self.link = link
        super()
      end

      def call
        return unless link.forced_revokation_due?

        revoke_registrations!
        return unless link.reload.required_revokation_count == 0

        link.update(status: :auto_forced_fullfilled)
        notify_organization_manager(link)
      end

      private

      def revoke_registrations!
        registrations_to_revoke.each do |registration|
          revoke_registration!(registration, link)
        end
      end

      def notify_organization_manager(link)
        # tells the organization manager that the revokation is done
        OrganizationMailer.with(
          organization: link.organization, revoked_registrations: registrations_to_revoke
        ).notify_organization_manager_revokation_done.deliver_later
      end

      def revoke_registration!(registration, link)
        ActiveRecord::Base.transaction do
          registration.revoke_access!(forced_revokation_link: link, rationale: 'forced_revokation')
          link.update(required_revokation_count: link.required_revokation_count - 1)
        end
      end

      def registrations_to_revoke
        @registrations_to_revoke ||= Registration.where(
          product_id: link.product_id,
          organization_id: link.organization_id
        ).access_status_granted.first(link.required_revokation_count)
      end
    end
  end
end
