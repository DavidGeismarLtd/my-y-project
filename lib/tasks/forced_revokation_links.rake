# frozen_string_literal: true

# TODO: add logs
namespace :forced_revokation_links do
  desc 'send email to organization manager to ask them to take action on a forced revokation link'
  task notify_organization_manager_action_requested: :environment do
    ForcedRevokationLink.where.not(required_revokation_count: 0, status: :active).each do |forced_revokation_link|
      Organizations::ForcedRevokationLinkMailer.with(forced_revokation_link: forced_revokation_link).alert.deliver
    end
  end

  task revoke_expired_registration: :environment do
    ForcedRevokationLink.overdue.find_each do |link|
      Subscriptions::Organizations::ExecuteAutoRevokationForOverduedLinkService.call(link: link)
    end
  end
end
