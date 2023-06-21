# == Schema Information
#
# Table name: registrations
#
#  id                             :bigint           not null, primary key
#  access_status                  :string
#  closed_at                      :datetime
#  granted_at                     :datetime
#  learning_item_type             :string
#  lms_data                       :jsonb            not null
#  revoked_at                     :datetime
#  stripe_subscription_status     :string
#  created_at                     :datetime
#  updated_at                     :datetime
#  account_id                     :bigint           not null
#  learning_item_id               :bigint
#  lms_id                         :string
#  organization_credit_id         :bigint
#  organization_id                :bigint
#  payment_transaction_id         :bigint
#  product_id                     :bigint
#  stripe_revokation_event_id     :bigint
#  stripe_subscription_id         :string
#  subscription_id                :bigint
#  training_budget_transaction_id :bigint
#  user_id                        :bigint           not null
#
# Indexes
#
#  index_registrations_on_account_id                      (account_id)
#  index_registrations_on_account_id_and_lms_id           (account_id,lms_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_registrations_on_learning_item                   (learning_item_type,learning_item_id)
#  index_registrations_on_organization_credit_id          (organization_credit_id)
#  index_registrations_on_organization_id                 (organization_id)
#  index_registrations_on_payment_transaction_id          (payment_transaction_id)
#  index_registrations_on_product_id                      (product_id)
#  index_registrations_on_stripe_revokation_event_id      (stripe_revokation_event_id)
#  index_registrations_on_subscription_id                 (subscription_id)
#  index_registrations_on_training_budget_transaction_id  (training_budget_transaction_id)
#  index_registrations_on_user_and_learning_item          (user_id,learning_item_type,learning_item_id)
#  index_registrations_on_user_id                         (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe Registration, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }

  describe 'grant_access!' do
    let(:registration) do
      create(:registration, account:, user:)
    end
    before do
      allow(registration).to receive(:add_user_to_learning_item_on_lms).and_return(true)
    end
    it 'creates a new access_history of type granted' do
      expect { registration.grant_access! }.to change { AccessHistory.count }.by(1)
      expect(AccessHistory.last.status).to eq('granted')
    end
    it 'updates registration status to granted' do
      registration.grant_access!
      expect(registration.access_status).to eq('granted')
    end

    context 'with stripe event' do
      let(:stripe_event) do
        create(:stripe_event, account:)
      end
      it 'associates access_history to stripe_event' do
        registration.grant_access!(stripe_event:)
        expect(AccessHistory.last.stripe_event_id).to eq(stripe_event.id)
      end
    end
  end

  describe 'revoke_access!' do
    let(:registration) do
      create(:registration, account:, user:)
    end
    before do
      allow(registration).to receive(:remove_from_learning_item).and_return(true)
    end
    it 'creates a new access_history of type revoked' do
      expect { registration.revoke_access! }.to change { AccessHistory.count }.by(1)
      expect(AccessHistory.last.status).to eq('revoked')
    end
    it 'updates registration status to granted' do
      registration.revoke_access!
      expect(registration.access_status).to eq('revoked')
    end

    context 'with stripe event' do
      let(:stripe_event) do
        create(:stripe_event, account:)
      end
      it 'associates access_history to stripe_event' do
        registration.revoke_access!(stripe_event:)
        expect(AccessHistory.last.stripe_event_id).to eq(stripe_event.id)
      end
    end
  end
end
