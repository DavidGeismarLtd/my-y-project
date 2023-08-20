module Subscriptions
  module Organizations
    class ExecuteAutoRevocationForOverduedLinkService < ApplicationService
      attr_accessor :link

      def initialize(link:)
        self.link = link
        super()
      end

      def call
        return unless link.forced_revocation_due?

        revoke_registrations!
        return unless link.reload.required_revocation_count == 0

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
        # tells the organization manager that the revocation is done
        OrganizationMailer.with(
          organization: link.organization, revoked_registrations: registrations_to_revoke
        ).notify_organization_manager_revocation_done.deliver_later
      end

      def revoke_registration!(registration, link)
        ActiveRecord::Base.transaction do
          registration.revoke_access!(forced_revocation_link: link, rationale: 'forced_revocation')
          link.update(required_revocation_count: link.required_revocation_count - 1)
        end
      end

      def registrations_to_revoke
        @registrations_to_revoke ||= Registration.where(
          product_id: link.product_id,
          organization_id: link.organization_id
        ).access_status_granted.first(link.required_revocation_count)
      end
    end
  end
end
