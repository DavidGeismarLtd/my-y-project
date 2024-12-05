module Organizations
  class SendForcedRevocationEmailsService < ApplicationService
    attr_accessor(
      :revocation_notice_period_in_days,
      :account
    )

    def initialize(account)
      self.account = account
      self.revocation_notice_period_in_days = account.global_config.revocation_notice_period_in_days
      super()
    end

    def call
      account.forced_revocation_links.status_unfullfilled.each do |forced_revocation_link|
        send_email!(forced_revocation_link) if notifications_are_due?(forced_revocation_link)
      end
    end

    private

    def notifications_are_due?(forced_revocation_link)
      Date.today >= forced_revocation_link.start_notifications_date
    end

    def send_email!(forced_revocation_link)
      Organizations::ForcedRevocationLinkMailer.with(forced_revocation_link:).alert.deliver_later
    end
  end
end
