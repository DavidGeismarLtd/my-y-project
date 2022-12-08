require 'rails_helper'

RSpec.describe AddFieldToUserService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, name: account_name) }
    let(:shop) { create(:shop, account:) }
    let(:user) { create(:user, :customer, account:) }
    let(:stripe_event) { create(:stripe_event, account:) }
    let(:payment_transaction) do
      create(
        :payment_transaction,
        user:,
        shop:,
        account:,
        stripe_event:,
        stripe_checkout_session: {
          customer: {
            address: {
              country: 'FR'
            }
          }
        }
      )
    end

    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      allow(user).to receive(:add_custom_fields_on_lms).and_return(nil)
    end

    subject do
      AddFieldToUserService.call(
        account:,
        payment_transaction:,
        user:
      )
    end
    context 'account not present in configuration configured' do
      let(:account_name) { 'random_name_not_present_in_config' }
      it 'returns nil' do
        expect(subject).to eq(nil)
      end
    end
    context 'account configured #prestashop' do
      let(:account_name) { 'prestashop' }
      it 'creates the custom field for the user' do
        subject
        expect(user).to have_received(:add_custom_fields_on_lms).with([
                                                                        {
                                                                          'customFieldId' => '#customFieldToAddId',
                                                                          'value' => 'FR'
                                                                        }
                                                                      ])
      end
    end
  end
end
