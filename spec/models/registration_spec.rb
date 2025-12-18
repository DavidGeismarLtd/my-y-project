# == Schema Information
#
# Table name: registrations
#
#  id                             :bigint           not null, primary key
#  access_status                  :string
#  closed_at                      :datetime
#  last_granted_at                :datetime
#  last_revoked_at                :datetime
#  learning_item_type             :string
#  lifecycle                      :string           default("live"), not null
#  lms_data                       :jsonb            not null
#  source                         :string           default("rum"), not null
#  stripe_subscription_status     :string
#  created_at                     :datetime
#  updated_at                     :datetime
#  account_id                     :bigint           not null
#  invoice_id                     :bigint
#  learning_item_id               :bigint
#  lms_id                         :string
#  organization_credit_id         :bigint
#  organization_id                :bigint
#  payment_transaction_id         :bigint
#  product_id                     :bigint
#  registration_request_id        :bigint
#  stripe_revocation_event_id     :bigint
#  stripe_subscription_id         :string
#  subscription_id                :bigint
#  training_budget_transaction_id :bigint
#  user_id                        :bigint           not null
#
# Indexes
#
#  index_registrations_on_account_id                      (account_id)
#  index_registrations_on_account_id_and_lms_id           (account_id,lms_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_registrations_on_invoice_id                      (invoice_id)
#  index_registrations_on_learning_item                   (learning_item_type,learning_item_id)
#  index_registrations_on_organization_credit_id          (organization_credit_id)
#  index_registrations_on_organization_id                 (organization_id)
#  index_registrations_on_payment_transaction_id          (payment_transaction_id)
#  index_registrations_on_product_id                      (product_id)
#  index_registrations_on_registration_request_id         (registration_request_id)
#  index_registrations_on_stripe_revocation_event_id      (stripe_revocation_event_id)
#  index_registrations_on_subscription_id                 (subscription_id)
#  index_registrations_on_training_budget_transaction_id  (training_budget_transaction_id)
#  index_registrations_on_user_and_learning_item          (user_id,learning_item_type,learning_item_id)
#  index_registrations_on_user_id                         (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (registration_request_id => registration_requests.id)
#  fk_rails_...  (stripe_revocation_event_id => stripe_events.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe Registration, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }

  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:product).optional }
    it { should belong_to(:organization).optional }
    it { should belong_to(:payment_transaction).optional }
    it { should belong_to(:organization_credit).optional }
    it { should belong_to(:training_budget_transaction).optional }
    it { should belong_to(:subscription).optional }
    it { should have_many(:stripe_events) }
    it { should have_many(:access_histories).dependent(:destroy) }
  end

  describe 'validations' do
    subject { create(:registration, access_status: 'granted', account:) }
    context "there can't be two registrations with status granted for the same user & learning item" do
      let(:another_registration) do
        build(:registration, user: subject.user, learning_item: subject.learning_item,
                             learning_item_type: subject.learning_item_type, access_status: 'granted', account:)
      end

      it "doesn't allow to create another registration with status granted for the same user" do
        expect(another_registration).not_to be_valid
      end
    end

    context 'there can be two registrations with two different status for the same user & learning item' do
      let(:another_registration) do
        build(:registration, user: subject.user, learning_item: subject.learning_item,
                             learning_item_type: subject.learning_item_type, access_status: 'revoked', account:)
      end

      it "doesn't allow to create another registration with status granted for the same user" do
        expect(another_registration).to be_valid
      end
    end

    it { should validate_uniqueness_of(:lms_id).scoped_to(:account_id).allow_blank }
  end

  # describe 'only_one_granted_user_learning_item' do
  #   let(:product) { create(:product, account:) }
  #   let(:learning_item) { create(:three_sixty_learning_session, account:) }
  #   let!(:another_registration) do
  #     create(:registration,
  #            user: user,
  #            account: account,
  #            product: product,
  #            learning_item: learning_item,
  #            learning_item_type: learning_item.class.to_s
  #     )
  #   end

  #   it 'adds an error if another registration is granted for the same user and learning item' do
  #     another_registration.update(access_status: 'granted')
  #     registration.update(access_status: 'granted')
  #     expect(registration.errors[:status]).to include('Only one user learning item can have a status of granted at a time.')
  #   end
  # end

  describe '#swap!' do
    # setup the necessary test data and expectations here
  end

  describe '#swap_from_revoked_to_granted!' do
    let(:registration) { create(:registration, access_status: 'revoked', account:, last_granted_at: nil) }
    let!(:organization_credit) { create(:organization_credit, status: 'valid', account:, registration:) }
    it 'changes access_status to granted and updates other related attributes' do
      expect(registration).to receive(:add_user_to_learning_item_on_lms)
      expect { registration.swap_from_revoked_to_granted! }
        .to change { registration.reload.access_status }.from('revoked').to('granted')
        .and change { registration.reload.last_granted_at }.from(nil).to(a_kind_of(Time))
        .and change { registration.organization_credit.reload.status }.from('valid').to('used')
    end
  end

  describe '#swap_from_granted_to_revoke!' do
    let(:another_registration) { create(:registration, access_status: 'granted', account:, last_revoked_at: nil) }
    let!(:another_organization_credit) do
      create(:organization_credit, status: 'used', account:, registration: another_registration)
    end
    it 'changes access_status to revoked and updates other related attributes' do
      expect(another_registration).to receive(:remove_from_learning_item)
      expect { another_registration.swap_from_granted_to_revoke! }
        .to change { another_registration.reload.access_status }.from('granted').to('revoked')
        .and change { another_registration.reload.last_revoked_at }.from(nil).to(a_kind_of(Time))
        .and change { another_registration.organization_credit.reload.status }.from('used').to('valid')
    end
  end

  describe 'grant_access!' do
    let(:registration) do
      create(:registration, account:, user:)
    end
    before do
      allow(registration).to receive(:add_user_to_learning_item_on_lms).and_return(true)
    end
    it 'creates a new access_history of type granted and with a rationale' do
      expect { registration.grant_access!(rationale: 'item_purchased') }.to change { AccessHistory.count }.by(1)
      expect(AccessHistory.last.status).to eq('granted')
      expect(AccessHistory.last.rationale).to eq('item_purchased')
    end
    it 'updates registration status to granted' do
      registration.grant_access!(rationale: 'item_purchased')
      expect(registration.access_status).to eq('granted')
    end

    context 'with stripe event' do
      let(:stripe_event) do
        create(:stripe_event, account:)
      end
      it 'associates access_history to stripe_event' do
        registration.grant_access!(rationale: 'item_purchased', stripe_event:)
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
    it 'creates a new access_history of type revoked and with a rationale' do
      expect { registration.revoke_access!(rationale: 'subscription_canceled') }.to change { AccessHistory.count }.by(1)
      expect(AccessHistory.last.status).to eq('revoked')
      expect(AccessHistory.last.rationale).to eq('subscription_canceled')
    end

    it 'updates registration status to granted' do
      registration.revoke_access!(rationale: 'subscription_canceled')
      expect(registration.access_status).to eq('revoked')
    end

    context 'with stripe event' do
      let(:stripe_event) do
        create(:stripe_event, account:)
      end
      it 'associates access_history to stripe_event' do
        registration.revoke_access!(rationale: 'subscription_canceled', stripe_event:)
        expect(AccessHistory.last.stripe_event_id).to eq(stripe_event.id)
      end
    end
  end
end
