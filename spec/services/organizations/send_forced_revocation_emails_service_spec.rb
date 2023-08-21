# spec/services/organizations/send_forced_revocation_emails_service_spec.rb

require 'rails_helper'

RSpec.describe Organizations::SendForcedRevocationEmailsService do
  describe '#call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:organization) { create(:organization, :with_organization_owner, account:) }
    let!(:forced_revocation_link) do
      create(:forced_revocation_link, organization:, status: 'unfullfilled', account:,
                                      forced_revocation_date:)
    end
    let(:service) { described_class.new(account) }

    before do
      allow(Organizations::ForcedRevocationLinkMailer).to receive_message_chain(:with, :alert, :deliver)
    end
    context 'when revocation start notification date has started' do
      let(:forced_revocation_date) { Date.today + 4.days }
      it 'sends emails for due unfullfilled forced revocation links' do
        expect(Organizations::ForcedRevocationLinkMailer).to receive(:with).with(forced_revocation_link:).and_call_original
        service.call
      end
    end

    context 'when revocation link is not due' do
      let(:forced_revocation_date) { Date.today + 30.days }
      it 'does not send emails for not due unfullfilled forced revocation links' do
        expect(Organizations::ForcedRevocationLinkMailer).not_to receive(:with).with(forced_revocation_link:)
        service.call
      end
    end
  end
end
