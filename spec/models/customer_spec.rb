# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
#  access_control_list          :jsonb
#  email                        :string           default("")
#  encrypted_password           :string           default(""), not null
#  first_name                   :string
#  invitation_accepted_at       :datetime
#  invitation_created_at        :datetime
#  invitation_limit             :integer
#  invitation_sent_at           :datetime
#  invitation_token             :string
#  invitations_count            :integer          default(0)
#  invited_by_type              :string
#  last_name                    :string
#  lms_creation_status          :string
#  lms_data                     :jsonb            not null
#  lms_email                    :string
#  lms_suspension_date          :datetime
#  onboarding_tour_completed    :boolean          default(FALSE), not null
#  onboarding_tour_current_step :integer          default(0)
#  preferred_language           :string
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  stripe_data                  :jsonb
#  tax_number                   :string
#  title                        :string
#  type                         :string           default("Customer")
#  uid                          :string
#  username                     :string           not null
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#  invited_by_id                :bigint
#  lms_id                       :string
#  organization_id              :bigint
#  paystack_live_customer_id    :string
#  paystack_test_customer_id    :string
#  stripe_live_customer_id      :string
#  stripe_test_customer_id      :string
#
# Indexes
#
#  index_users_on_account_id                         (account_id)
#  index_users_on_invitation_token                   (invitation_token) UNIQUE
#  index_users_on_invited_by_id                      (invited_by_id)
#  index_users_on_invited_by_type_and_invited_by_id  (invited_by_type,invited_by_id)
#  index_users_on_lms_id_and_account_id              (lms_id,account_id) UNIQUE
#  index_users_on_organization_id                    (organization_id)
#  index_users_on_reset_password_token               (reset_password_token) UNIQUE
#  index_users_on_username_and_account_id            (username,account_id) UNIQUE
#  uniq_non_collab_email_per_account                 (lower((email)::text), account_id) UNIQUE WHERE (((type)::text <> 'Collaborator'::text) AND (email IS NOT NULL) AND ((email)::text <> ''::text))
#
require 'rails_helper'

RSpec.describe Customer, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:customer) { create(:customer, account:) }

  describe 'associations' do
    it { should have_many(:tickets).dependent(:nullify) }
    it { should have_many(:payment_transactions).dependent(:nullify) }
    it { should have_many(:invoices).dependent(:destroy) }
    it { should have_one(:billing_detail).dependent(:destroy) }
    it { should have_many(:custom_field_values).dependent(:destroy) }
    it { should have_many(:custom_field_definitions).through(:custom_field_values) }
  end

  describe 'callbacks' do
    it 'notifies admin after create' do
      allow(AccountNotificationsMailer).to receive_message_chain(:with, :new_customer, :deliver_later).and_return(true)
      create(:customer, account:)
      expect(AccountNotificationsMailer).to have_received(:with)
    end

    it 'sets billing detail after create if not present' do
      expect(customer.billing_detail).to be_present
    end
  end

  describe 'methods' do
    describe '#registration_for_product' do
      it 'returns the registration for the given product' do
        product = create(:product, account:)
        registration = create(:registration, product:, user: customer, account:)
        expect(customer.registration_for_product(product)).to eq(registration)
      end
    end

    describe '#registration_granted_for_product' do
      it 'returns the granted registration for the given product' do
        product = create(:product, account:)
        registration = create(:registration, product:, user: customer, access_status: 'granted',
                                             account:)
        expect(customer.registration_granted_for_product(product)).to eq(registration)
      end
    end

    describe '#lms_email_alias' do
      it 'generates the correct LMS email alias' do
        alias_key = "##{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
        email_parts = customer.email.split('@')
        expected_alias = "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
        expect(customer.lms_email_alias).to eq(expected_alias)
      end
    end

    describe '#notify_admin' do
      it 'does not notify admin if skip_admin_notification is true' do
        customer.skip_admin_notification = true
        expect(AccountNotificationsMailer).not_to receive(:with)
        customer.notify_admin
      end

      it 'notifies admin if skip_admin_notification is false' do
        customer.skip_admin_notification = false
        expect(AccountNotificationsMailer).to receive(:with).with(customer:).and_return(double(new_customer: double(deliver_later: true)))
        customer.notify_admin
      end
    end

    describe '#set_billing_detail' do
      it 'creates a billing detail if not present' do
        customer.billing_detail.destroy
        customer.set_billing_detail
        expect(customer.billing_detail).to be_present
      end

      it 'does not create a billing detail if one already exists' do
        expect { customer.set_billing_detail }.not_to change { customer.billing_detail }
      end
    end

    describe '#find_or_create_on_lms' do
      it 'calls the Moodle FindOrCreateUserService' do
        expect(LearningManagementSystems::FindOrCreateUserService).to receive(:call).with(user: customer, locale: 'fr')
        customer.find_or_create_on_lms
      end
    end
  end
end
