# frozen_string_literal: true

# TODO: add logs
namespace :forced_revocation_links do
  desc 'send email to organization manager to ask them to take action on a forced revocation link'
  task notify_organization_manager_action_requested: :environment do
    Account.find_each do |account|
      Organizations::SendForcedrevocationEmailsService.call(account: account)
    end
  end

  task revoke_expired_registration: :environment do
    ForcedrevocationLink.overdue.find_each do |link|
      Subscriptions::Organizations::ExecuteAutorevocationForOverduedLinkService.call(link: link)
    end
  end
end
