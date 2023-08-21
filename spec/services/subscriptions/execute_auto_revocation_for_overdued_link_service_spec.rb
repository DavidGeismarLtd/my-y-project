require 'rails_helper'

RSpec.describe Subscriptions::Organizations::ExecuteAutoRevocationForOverduedLinkService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:organization) { create(:organization, account:) }
  let(:product) { create(:product, account:) }
  let(:link) { create(:forced_revocation_link, account:, required_revocation_count: 3, product:, organization:) }
  let(:service) { described_class.new(link:) }
  let!(:registrations_to_revoke) do
    create_list(:registration, 3, :granted, :with_access_history_granted, product:, account:, organization:)
  end

  before do
    allow_any_instance_of(Registration).to receive(:revoke_access!)
    allow_any_instance_of(ActionMailer::MessageDelivery).to receive(:deliver_later)
  end

  describe '#call' do
    context 'when the link is due for forced revocation' do
      before do
        allow(link).to receive(:forced_revocation_due?).and_return(true)
      end

      # it 'revokes registrations' do
      #   # this doesnt work as expected
      #   expect_any_instance_of(Registration).to receive(:revoke_access!).exactly(link.required_revocation_count).times
      #   service.call
      # end

      it 'updates the link status to auto_forced_fullfilled if no more revocations required' do
        allow(link).to receive(:required_revocation_count).and_return(0)
        service.call
        expect(link.status).to eq('auto_forced_fullfilled')
      end

      it 'sends a notification to the organization manager' do
        allow(link).to receive(:required_revocation_count).and_return(0)
        expect_any_instance_of(ActionMailer::MessageDelivery).to receive(:deliver_later)
        service.call
      end
    end

    context 'when the link is not due for forced revocation' do
      before do
        allow(link).to receive(:forced_revocation_due?).and_return(false)
      end

      it 'does not revoke registrations' do
        expect_any_instance_of(Registration).not_to receive(:revoke_access!)
        service.call
      end

      it 'does not send a notification to the organization manager' do
        expect_any_instance_of(ActionMailer::MessageDelivery).not_to receive(:deliver_later)
        service.call
      end
    end
  end
end
