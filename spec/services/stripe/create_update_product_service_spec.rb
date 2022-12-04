require 'rails_helper'

RSpec.describe Stripe::CreateUpdateProductService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config)
    end
    let!(:shop) { create(:shop, currency: 'EUR', account:) }
    let(:stripe_checkout_mode) { 'payment' }

    let(:product) do
      create(
        :product,
        account:,
        stripe_live_product_id:,
        stripe_test_product_id:,
        stripe_product_name: 'stripe_product_name',
        stripe_product_description: 'stripe_product_description'
      )
    end

    before do
      allow(Stripe::Product).to receive(:create).and_return(
        OpenStruct.new(id: 'stripe_product_id')
      )
      allow(Stripe::Product).to receive(:update).and_return(
        OpenStruct.new(id: 'stripe_product_id')
      )
    end

    let(:subject) do
      Stripe::CreateUpdateProductService.call(
        product:
      )
    end

    context 'stripe_live_product_id -  nil' do
      let(:stripe_live_product_id) { nil }
      let(:stripe_test_product_id) { 'stripe_test_product_id' }
      it 'creates a stripe product with tax_behavior exclusive' do
        expect(Stripe::Product).to receive(:create).with(
          {
            name: 'stripe_product_name',
            description: 'stripe_product_description',
            images: ['https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'],
            url: 'http://random.lvh.me/fr/products/formation-1'
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
        subject
      end

      it 'sets the stripe_live_product_id column in product' do
        subject
        expect(product.stripe_live_product_id).to eq('stripe_product_id')
      end
    end

    context 'stripe_live_product_id - present' do
      let(:stripe_live_product_id) { 'stripe_live_product_id' }
      let(:stripe_test_product_id) { 'stripe_test_product_id' }
      it 'updates the live product on stripe' do
        expect(Stripe::Product).to receive(:update).with(
          'stripe_product_id',
          {
            name: 'stripe_product_name',
            description: 'stripe_product_description',
            images: ['https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'],
            url: 'http://random.lvh.me/fr/products/formation-1'
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
        subject
      end

      it 'updates the stripe_live_product_id column in product' do
        subject
        expect(product.stripe_live_product_id).to eq('stripe_live_product_id')
      end
    end

    context 'stripe_test_product_id -  nil' do
      let(:stripe_live_product_id) { 'stripe_live_product_id' }
      let(:stripe_test_product_id) { nil }
      it 'creates a stripe product with tax_behavior exclusive' do
        expect(Stripe::Product).to receive(:create).with(
          {
            name: 'stripe_product_name',
            description: 'stripe_product_description',
            images: ['https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'],
            url: 'http://random.lvh.me/fr/products/formation-1'
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
        subject
      end

      it 'sets the stripe_test_product_id column in product' do
        subject
        expect(product.stripe_test_product_id).to eq('stripe_product_id')
      end
    end

    # think about a better test for that
    context 'stripe_test_product_id - present' do
      let(:stripe_live_product_id) { 'stripe_live_product_id' }
      let(:stripe_test_product_id) { 'stripe_product_id' }
      it 'updates the test product on stripe' do
        pending
        expect(Stripe::Product).to receive(:update).with(
          'stripe_product_id',
          {
            name: 'stripe_product_name',
            description: 'stripe_product_description',
            images: ['https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'],
            url: 'http://random.lvh.me/fr/products/formation-1'
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
        subject
      end

      it 'updates the stripe_test_product_id column in product' do
        subject
        expect(product.stripe_test_product_id).to eq('stripe_product_id')
      end
    end
  end
end
