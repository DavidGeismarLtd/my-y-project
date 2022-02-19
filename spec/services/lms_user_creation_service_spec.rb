require 'rails_helper'

RSpec.describe HandleProductsService do
  describe '.perform' do
    let(:account) { create(:account, :with_global_config) }
    let(:shop) { create(:shop, account: account) }
    let(:customer) { customer }
    let(:sessions) { create_list(:session, 2) }
    let(:session_ids) { sessions.map(&:id).join(',') }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:payment_transaction) do
      create(:payment_transaction, account: account, stripe_event: stripe_event, user: customer, shop: shop)
    end
    let(:user_locale) { :en }
    let(:program) { create(:program, account: account) }

    subject do
      HandleProductsService.new(
        user_id: customer.id,
        session_ids: session_ids,
        payment_transaction_id: payment_transaction.id,
        user_locale: user_locale
      )
    end

    context 'user already exists on 360Learning' do
      context 'with sessions ids with group automations associated' do
        it 'should call  add_to_groups_on_360 with groups' do
          user.should_receive(:add_to_groups_on_360).with([group_one, group_two])
        end
      end

      context 'with no session ids' do
        it 'shouldnt call anything' do
          user.should_not_receive(:add_to_groups_on_360).with([])
        end
      end

      context 'with no session ids with no group automations' do
        it 'shouldnt call anything' do
          user.should_not_receive(:add_to_groups_on_360).with([])
        end
      end
    end

    context 'user doesnt exist on 360Learning' do
      context 'with sessions ids with group automations associated' do
        it 'should call find_or_create_on_360 with the associated groups' do
          user.should_receive(:find_or_create_on_360).with(user_locale, [group_one, group_two])
        end
      end

      context 'with no session ids' do
        it 'should call find_or_create_on_360 with no associated groups' do
          user.should_receive(:find_or_create_on_360).with(user_locale, [])
        end
      end

      context 'with no session ids with no group automations' do
        it 'should call find_or_create_on_360 with no associated groups' do
          user.should_receive(:find_or_create_on_360).with(user_locale, [])
        end
      end
    end
  end
end
