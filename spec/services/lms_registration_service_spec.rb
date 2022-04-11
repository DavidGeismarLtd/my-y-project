require 'rails_helper'

RSpec.describe LmsRegistrationService do
  describe '.perform' do
    let(:customer) { customer }
    let(:payment_transaction) { create(:payment_transaction) }
    let(:user_locale) { :en }
    let(:session_no_group_automation) { create(:session) }
    let(:session_with_group_automation) { create(:session, :with_group_item) }

    subject do
      LmsRegistrationService.call(
        user_id: customer.id,
        products: products_learning_items,
        payment_transaction_id: payment_transaction.id,
        locale: user_locale
      )
    end

    context 'user already has a 360 learning account' do
      let(:customer) { create(:user, :customer, learning_360_id: 'test') }
      context 'with no group automations' do
        let(:products_learning_items) do
          [
            {
              product: 1,
              learning_item: session_no_group_automation.to_global_id.to_s
            }
          ]
        end
        it 'should find the existing user on 360Learning' do
          customer.should_receive(:add_to_groups_on_360).with([])
          subject
        end
      end

      context 'with one group automation' do
        let(:products_learning_items) do
          [
            {
              product: 1,
              learning_item: session_with_group_automation.to_global_id.to_s
            }
          ]
        end
        it 'works' do
          customer.should_receive(:add_to_groups_on_360).with([first_group])
        end
      end

      context 'with two group automations' do
        pending
        let(:products_learning_items) do
          [{
            product: 1,
            learning_item: session1.to_global_id.to_s
          }]
        end
        it 'works' do
          customer.should_receive(:add_to_groups_on_360).with([first_group, second_group])
          subject
        end
      end
    end
    context 'User doesnt have a 360Learning account' do
      let(:customer) { create(:user, :customer, learning_360_id: nil) }
      context 'with no group automations' do
        let(:products_learning_items) do
          [{
            product: 1,
            learning_item: session_no_group_automation.to_global_id.to_s
          }]
        end
        it 'works' do
          customer.should_receive(:find_or_create_on_360).with('en', [])
          subject
        end
      end
      context 'with one group automation' do
        let(:products_learning_items) do
          [{
            product: 1,
            learning_item: session_with_group_automation.first.to_global_id.to_s
          }]
        end
        it 'works' do
          customer.should_receive(:find_or_create_on_360).with('en', [first_group])
          subject
        end
      end
      context 'with two group automations' do
        pending
        let(:products_learning_items) do
          [
            {
              product: 1,
              learning_item: session_1.to_global_id.to_s
            }
          ]
        end
        it 'works' do
          customer.should_receive(:find_or_create_on_360).with('en', [first_group, second_group])
          subject
        end
      end
    end
  end
end
