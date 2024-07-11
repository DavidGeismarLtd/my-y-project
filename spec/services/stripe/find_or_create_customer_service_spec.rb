# spec/services/stripe/find_or_create_customer_service_spec.rb

require 'rails_helper'

RSpec.describe Stripe::FindOrCreateCustomerService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:billing_detail) do
    create(
      :billing_detail,
      account:,
      company_name: 'Company Name',
      contact_email: 'contact@email.com',
      contact_phone: '123456789',
      line_1: '123 Main Street',
      line_2: 'Apt 4',
      city: 'Somewhere',
      postal_code: '12345',
      country: 'USA',
      contact_first_name: 'John',
      contact_last_name: 'Doe',
      first_name: 'Rémi',
      last_name: 'Gérard',
      email: 'remi@gmail.com',
      phone: '987654321',
      billable_kind:
    )
  end
  let(:organization) do
    org = build(:organization, account:)
    org.billing_detail = billing_detail
    org.save
    org
  end
  let(:billable) { organization }
  let(:billable_kind) { 'company' }

  let(:stripe_mode) { 'test' }
  let(:stripe_customer) { double('Stripe::Customer', id: 'stripe_customer_id') }

  subject { described_class.new(billable:, stripe_mode:) }

  before do
    allow(Stripe::Customer).to receive(:create).and_return(stripe_customer)
    allow(Stripe::Customer).to receive(:retrieve).and_return(stripe_customer)
    allow(Stripe::Customer).to receive(:update).and_return(stripe_customer)
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.billable).to eq(billable)
      expect(subject.account).to eq(account)
      expect(subject.stripe_mode).to eq(stripe_mode)
      expect(subject.billing_detail).to eq(billing_detail)
    end
  end

  describe '#call' do
    context 'when billable has an existing stripe customer id' do
      before do
        allow(billable).to receive("stripe_#{stripe_mode}_customer_id").and_return('existing_customer_id')
      end

      context 'when billing details are present' do
        it 'updates the stripe customer with billing details' do
          expect(Stripe::Customer).to receive(:update).with(
            'existing_customer_id',
            any_args
          )
          subject.call
        end
      end

      context 'when billing details are not present' do
        before do
          allow(subject).to receive(:billing_detail).and_return(nil)
        end

        it 'retrieves the stripe customer' do
          expect(Stripe::Customer).to receive(:retrieve).with(
            'existing_customer_id',
            any_args
          )
          subject.call
        end
      end
    end

    context 'when billable does not have an existing stripe customer id' do
      before do
        allow(billable).to receive("stripe_#{stripe_mode}_customer_id").and_return(nil)
      end

      it 'creates a new stripe customer' do
        expect(Stripe::Customer).to receive(:create).with(
          any_args
        )
        subject.call
      end
    end

    it 'updates the billable with the stripe customer id' do
      subject.call
      expect(billable.reload.send("stripe_#{stripe_mode}_customer_id")).to eq('stripe_customer_id')
    end
  end

  describe '#stripe_customer_params' do
    context 'when billing detail is a company' do
      before do
        allow(billing_detail).to receive(:billable_kind_company?).and_return(true)
      end

      it 'returns the correct stripe customer parameters with custom fields' do
        params = subject.send(:stripe_customer_params)
        expect(params).to include(
          email: billing_detail.contact_email,
          name: billing_detail.company_name,
          phone: billing_detail.contact_phone,
          preferred_locales: [account.default_language_code],
          address: {
            line1: billing_detail.line_1,
            line2: billing_detail.line_2,
            city: billing_detail.city,
            postal_code: billing_detail.postal_code,
            country: billing_detail.country
          },
          custom_fields: [
            { name: 'Contact full name', value: billing_detail.contact_full_name },
            { name: 'Company Number', value: billing_detail.company_number },
            { name: 'Tax Number', value: billing_detail.tax_number }
          ]
        )
      end
    end

    context 'when billing detail is not a company' do
      before do
        allow(billing_detail).to receive(:billable_kind_company?).and_return(false)
      end

      it 'returns the correct stripe customer parameters without custom fields' do
        params = subject.send(:stripe_customer_params)
        expect(params).to include(
          email: billing_detail.email,
          name: "#{billing_detail.first_name} #{billing_detail.last_name}",
          phone: billing_detail.phone,
          preferred_locales: [account.default_language_code],
          address: {
            line1: billing_detail.line_1,
            line2: billing_detail.line_2,
            city: billing_detail.city,
            postal_code: billing_detail.postal_code,
            country: billing_detail.country
          }
        )
        expect(params).not_to have_key(:custom_fields)
      end
    end
  end
end
