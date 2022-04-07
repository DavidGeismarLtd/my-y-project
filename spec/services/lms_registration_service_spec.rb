require 'rails_helper'

RSpec.describe LmsRegistrationService do
  describe '.perform' do
    let(:customer) { customer }
    let(:sessions) { create(:session, :with_group_item) }
    let(:payment_transaction) { create(:payment_transaction) }
    let(:user_locale) { :en }

    subject do
      LmsRegistrationService.new(
        user_id: customer.id,
        session_ids: sessions.pluck(:id).split(','),
        payment_transaction_id: payment_transaction.id,
        user_locale: user_locale
      )
    end

    before do
      subject.perform
    end

    context 'user already has a 360 learning account' do
      let(:customer) { create(:user, :customer, learning_360_id: 'test') }
      context 'with no group automations' do
        let(:sessions) { create(:session, 2) }
        it 'should find the existing user on 360Learning' do
          customer.should_receive(:add_to_groups_on_360).with([])
        end
      end

      context 'with one group automation' do
        let(:sessions) { [create(:session, :with_group_item, 1)] }
        it 'works' do
          customer.should_receive(:add_to_groups_on_360).with([first_group])
        end
      end

      context 'with two group automations' do
        let(:sessions) { create(:session, :with_group_item, 2) }
        it 'works' do
          customer.should_receive(:add_to_groups_on_360).with([first_group, second_group])
        end
      end
    end
    context 'User doesnt have a 360Learning account' do
      let(:customer) { create(:user, :customer, learning_360_id: nil) }
      context 'with no group automations' do
        let(:sessions) { create(:session, 2) }
        it 'works' do
          customer.should_receive(:find_or_create_on_360).with(locale, [])
        end
      end
      context 'with one group automation' do
        let(:sessions) { [create(:session, :with_group_item, 1)] }
        it 'works' do
          customer.should_receive(:find_or_create_on_360).with(locale, [first_group])
        end
      end
      context 'with two group automations' do
        let(:sessions) { create(:session, :with_group_item, 2) }

        it 'works' do
          customer.should_receive(:find_or_create_on_360).with(locale, [first_group, second_group])
        end
      end
    end
  end
end
