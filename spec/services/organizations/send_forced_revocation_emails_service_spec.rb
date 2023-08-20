# spec/services/organizations/send_forced_revocation_emails_service_spec.rb

require 'rails_helper'

RSpec.describe Organizations::SendForcedRevocationEmailsService do
  describe '#call' do
    let(:account) { create(:account, :with_global_config) }
    let!(:forced_revocation_link) do
      create(:forced_revocation_link, status: 'unfullfilled', account:)
    end
    let(:service) { described_class.new(account) }

    before do
      allow(Organizations::ForcedrevocationLinkMailer).to receive_message_chain(:with, :alert, :deliver)
    end
    context 'when revocation start notification date has started' do
      before do
        allow(forced_revocation_link).to receive(:start_notifications_date).and_return(Date.today - 1.day)
      end
      it 'sends emails for due unfullfilled forced revocation links' do
        expect(Organizations::ForcedrevocationLinkMailer).to receive(:with).with(forced_revocation_link: forced_revocation_link_due).and_call_original
        service.call
      end
    end

    context 'when revocation link is not due' do
      before do
        allow(forced_revocation_link).to receive(:start_notifications_date).and_return(Date.today + 1.day)
      end
      it 'does not send emails for not due unfullfilled forced revocation links' do
        expect(Organizations::ForcedrevocationLinkMailer).not_to receive(:with).with(forced_revocation_link: forced_revocation_link_not_due)
        service.call
      end
    end
  end
end
