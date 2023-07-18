# frozen_string_literal: true

# TODO: add logs
namespace :forced_revokation_links do
  desc 'send email to organization manager to ask them to take action on a forced revokation link'
  task notify_organization_manager_action_requested: :environment do
    ForcedRevokationLink.where.not(required_revokation_count: 0, status: :active).each do |forced_revokation_link|
      ForcedRevokationLinkMailer.with(forced_revokation_link: forced_revokation_link).notify_organization_maanager_revokation_required.deliver_later
    end
  end

  task revoke_expired_registration: :environment do
    ForcedRevokationLink.where.not(required_revokation_count: 0).find_each do |link|
      if link.expiration_date >= Date.today
        registrations_to_revoke = Registration.where(
          product_id: link.product_id,
          organization_id: link.organization_id
        ).access_status_granted.first(link.required_revokation_count)
        registrations_to_revoke.each(&:revoke_access!)
        link.update(status: :expired)
        # tells the organization manager that the revokation is done
        OrganizationMailer.with(
          organization: link.organization, revoked_registrations: registrations_to_revoke
        ).notify_organization_manager_revokation_done.deliver_later
        
      end
    end
  end
end
