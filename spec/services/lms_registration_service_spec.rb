require 'rails_helper'

RSpec.describe LmsRegistrationService do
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
      LmsRegistrationService.new(
        user_id: customer.id,
        session_ids: session_ids,
        payment_transaction_id: payment_transaction.id,
        user_locale: user_locale
      )
    end
    context 'in general'
    context 'with one session' do
      let(:sessions) { create_list(:session, 1, program: program, account: account) }
      let(:customer) { create(:user, :customer, account: account, learning_360_id: 'test') }
      it 'should create 1 registration (1 per session)' do
        subject.perform
        expect(Registration.first.session.id).to eq(sessions.first.id)
        expect(Registration.first.user.id).to eq(customer.id)
      end
      it 'should add user to 1 session on 360Learning' do
        expect_any_instance_of(Registration).to receive(:add_user_to_session)
        subject.perform
      end
    end
  end
  # context 'user already has a 360 learning account' do
  #   let(:customer) { create(:user, :customer, account: account, learning_360_id: 'test') }
  #
  #
  #   context 'with no group automations' do
  #     let(:sessions) { create_list(:session, 2, program: program, account: account) }
  #     it 'should find the existing user on 360Learning' do
  #       customer.should_receive(:add_to_groups_on_360).with([])
  #     end
  #   end
  #   # context 'with one group automation' do
  #   #   let(:sessions) { [create(:session, :with_group_item, 1)] }
  #   #   it 'should call add_to_groups_on_360 with 1 groups' do
  #   #     customer.should_receive(:add_to_groups_on_360).with([first_group])
  #   #   end
  #   # end
  #   # context 'with two group automations' do
  #   #   let(:sessions) { create(:session, :with_group_item, 2) }
  #   #   it 'should call add_to_groups_on_360 with 2 groups' do
  #   #     customer.should_receive(:add_to_groups_on_360).with([first_group, second_group])
  #   #   end
  #   # end
  # end

  # context 'User doesnt have a 360Learning account' do
  #   let(:customer) { create(:user, :customer, learning_360_id: nil) }
  #
  #   context 'with no group automations' do
  #     let(:sessions) { create(:session, 2) }
  #     customer.should_receive(:find_or_create_on_360).with(locale, [])
  #   end
  #   context 'with one group automation' do
  #     let(:sessions) { [create(:session, :with_group_item, 1)] }
  #     customer.should_receive(:find_or_create_on_360).with(locale, [first_group])
  #   end
  #   context 'with two group automations' do
  #     let(:sessions) { create(:session, :with_group_item, 2) }
  #     customer.should_receive(:find_or_create_on_360).with(locale, [first_group, second_group])
  #   end
  # end
  # end
end
