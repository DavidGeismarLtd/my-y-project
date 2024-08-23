# spec/models/customer_spec.rb
require 'rails_helper'

RSpec.describe Customer, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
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
      expect(AccountNotificationsMailer).to receive(:with).with(customer:).and_return(double(new_customer: double(deliver_later: true)))
      customer.run_callbacks(:create) { true }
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
      context 'when account lms_type is moodle' do
        it 'calls the Moodle FindOrCreateUserService' do
          customer.account.update(lms_type: 'moodle')
          expect(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with(user: customer)
          customer.find_or_create_on_lms
        end
      end

      context 'when account lms_type is three_sixty_learning' do
        it 'calls the ThreeSixtyLearning FindOrCreateUserService' do
          customer.account.update(lms_type: 'three_sixty_learning')
          expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(user: customer)
          customer.find_or_create_on_lms
        end
      end

      context 'when account lms_type is rise_up' do
        it 'calls the RiseUp FindOrCreateUserService' do
          customer.account.update(lms_type: 'rise_up')
          expect(LearningManagementSystems::RiseUp::FindOrCreateUserService).to receive(:call).with(user: customer)
          customer.find_or_create_on_lms
        end
      end
    end
  end
end
