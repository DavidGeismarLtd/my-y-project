# frozen_string_literal: true

# TODO: add logs
namespace :forced_revocation_links do
  desc 'send email to organization manager to ask them to take action on a forced revocation link'
  task notify_organization_manager_action_requested: :environment do
    Account.find_each do |account|
      if account.global_config
        Organizations::SendForcedRevocationEmailsService.call(account)
      end
    end
  end

  task revoke_expired_registration: :environment do
    ForcedRevocationLink.overdue.find_each do |link|
      Subscriptions::Organizations::ExecuteAutorevocationForOverduedLinkService.call(link: link)
    end
  end
end
