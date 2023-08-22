require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:acquisition_mode) { 'tiered' }

  context 'tiered' do
    before do
      product.price_tiers = [
        build(:price_tier, min: 1, max: 5, price_without_tax_cents: 1000, price_with_tax_cents: 1200),
        build(:price_tier, min: 6, max: nil, price_without_tax_cents: 800, price_with_tax_cents: 1000)
      ]
      product.save(validate: false)
    end

    it 'calls Stripe::Checkout::Session#create with mode payment' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:mode]).to eq('payment')
      end
      subject
    end

    context 'when quantity is included in the first tiers' do
      let(:quantity) { 2 }
      it 'builds the right line items by picking up the right tiered price' do
        expect(Stripe::Checkout::Session).to receive(:create) do |args|
          expect(args[:line_items].size).to eq(1)
          expect(args[:line_items].first[:quantity]).to eq(2)
          expect(args[:line_items].first[:price_data][:unit_amount]).to eq(1000)
        end
        subject
      end
    end

    context 'when quantity is included in the second tiers' do
      let(:quantity) { 56 }
      it 'builds the right line items by picking up the right tiered price' do
        expect(Stripe::Checkout::Session).to receive(:create) do |args|
          expect(args[:line_items].size).to eq(1)
          expect(args[:line_items].first[:quantity]).to eq(56)
          expect(args[:line_items].first[:price_data][:unit_amount]).to eq(800)
        end
        subject
      end
    end
  end
end
