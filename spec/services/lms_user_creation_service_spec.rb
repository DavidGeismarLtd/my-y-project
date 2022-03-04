require 'rails_helper'

RSpec.describe LmsUserCreationService do
  describe '.perform' do
    let(:account) { create(:account, :with_global_config) }
    let(:shop) { create(:shop, account: account) }
    let(:customer) { create(:user, :customer, learning_360_id: learning_360_id, account: account) }
    let(:locale) { :en }
    let(:author) { create(:author, account: account) }
    let(:program) { create(:program, account: account, author: author) }

    subject do
      LmsUserCreationService.new(
        user_id: customer.id,
        session_ids: session_ids,
        group_ids: group_ids,
        locale: locale
      )
    end
    before do
      allow_any_instance_of(Customer).to receive(:find_or_create_on_360).and_return(nil)
    end

    context 'user already exists on 360Learning' do
      let(:learning_360_id) { '123' }
      context 'with sessions ids with group automations associated' do
        let(:group_1) { create(:group, account: account) }
        let(:session_1) { create(:session, account: account, program: program) }
        let!(:group_item_1) { create(:group_item, account: account, group: group_1, item: session_1) }
        let(:group_2) { create(:group, account: account) }
        let(:session_2) { create(:session, account: account, program: program) }
        let!(:group_item_2) { create(:group_item, account: account, group: group_2, item: session_2) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_ids) { [] }
        it 'should call  add_to_groups_on_360 with groups' do
          expect_any_instance_of(Customer).to receive(:add_to_groups_on_360)
          # .with([group_1, group_2])
          subject.perform
        end
      end

      context 'with sessions ids with group automations associated and group_ids' do
        let(:group_1) { create(:group, account: account) }
        let(:session_1) { create(:session, account: account, program: program) }
        let!(:group_item_1) { create(:group_item, account: account, group: group_1, item: session_1) }
        let(:group_2) { create(:group, account: account) }
        let(:session_2) { create(:session, account: account, program: program) }
        let!(:group_item_2) { create(:group_item, account: account, group: group_2, item: session_2) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_3) { create(:group, account: account) }
        let(:group_ids) { [group_3.id] }
        it 'should call add_to_groups_on_360 with groups from sessions and extra group' do
          expect_any_instance_of(Customer).to receive(:add_to_groups_on_360).with([group_1, group_2, group_3])
          subject.perform
        end
      end

      context 'with no session ids' do
        let(:session_ids) { [] }
        let(:group_ids) { [] }
        it 'shouldnt call anything' do
          customer.should_not_receive(:add_to_groups_on_360).with([])
          subject.perform
        end
      end

      context 'with session ids with no group automations' do
        let(:session_1) { create(:session, account: account, program: program) }
        let(:session_2) { create(:session, account: account, program: program) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_ids) { [] }
        it 'shouldnt call anything' do
          customer.should_not_receive(:add_to_groups_on_360).with([])
          subject.perform
        end
      end

      context 'with session ids with no group automations but with group_id' do
        let(:session_1) { create(:session, account: account, program: program) }
        let(:session_2) { create(:session, account: account, program: program) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_3) { create(:group, account: account) }
        let(:group_ids) { [group_3.id] }
        it 'shouldnt call anything' do
          expect_any_instance_of(Customer).to receive(:add_to_groups_on_360).with([group_3])
          subject.perform
        end
      end

      context 'with no session ids but with group_id' do
        let(:session_ids) { [] }
        let(:group_3) { create(:group, account: account) }
        let(:group_ids) { [group_3.id] }
        it 'shouldnt call anything' do
          expect_any_instance_of(Customer).to receive(:add_to_groups_on_360).with([group_3])
          subject.perform
        end
      end
    end

    context 'user doesnt exist on 360Learning' do
      let(:learning_360_id) { nil }
      context 'with sessions ids with group automations associated' do
        let(:group_1) { create(:group, account: account) }
        let(:session_1) { create(:session, account: account, program: program) }
        let!(:group_item_1) { create(:group_item, account: account, group: group_1, item: session_1) }
        let(:group_2) { create(:group, account: account) }
        let(:session_2) { create(:session, account: account, program: program) }
        let!(:group_item_2) { create(:group_item, account: account, group: group_2, item: session_2) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_ids) { [] }
        it 'should call find_or_create_on_360 with the associated groups' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(locale, [group_1, group_2])
          subject.perform
        end
      end

      context 'with sessions ids with group automations associated and group_ids' do
        let(:group_1) { create(:group, account: account) }
        let(:session_1) { create(:session, account: account, program: program) }
        let!(:group_item_1) { create(:group_item, account: account, group: group_1, item: session_1) }
        let(:group_2) { create(:group, account: account) }
        let(:session_2) { create(:session, account: account, program: program) }
        let!(:group_item_2) { create(:group_item, account: account, group: group_2, item: session_2) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_3) { create(:group, account: account) }
        let(:group_ids) { [group_3.id] }
        it 'should call add_to_groups_on_360 with groups from sessions and extra group' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(locale, [group_1, group_2, group_3])
          subject.perform
        end
      end

      context 'with no session ids' do
        let(:session_ids) { [] }
        let(:group_ids) { [] }
        it 'should call find_or_create_on_360 with no associated groups' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(locale, [])
          subject.perform
        end
      end

      context 'with session ids with no group automations' do
        let(:session_1) { create(:session, account: account, program: program) }
        let(:session_2) { create(:session, account: account, program: program) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_ids) { [] }
        it 'should call find_or_create_on_360 with no associated groups' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(locale, [])
          subject.perform
        end
      end

      context 'with session ids with no group automations but with group_id' do
        let(:session_1) { create(:session, account: account, program: program) }
        let(:session_2) { create(:session, account: account, program: program) }
        let(:session_ids) { [session_1.id, session_2.id] }
        let(:group_3) { create(:group, account: account) }
        let(:group_ids) { [group_3.id] }
        it 'shouldnt call anything' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(locale, [group_3])
          subject.perform
        end
      end

      context 'with no session ids but with group_id' do
        let(:session_ids) { [] }
        let(:group_3) { create(:group, account: account) }
        let(:group_ids) { [group_3.id] }
        it 'shouldnt call anything' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(locale, [group_3])
          subject.perform
        end
      end
    end
  end
end
