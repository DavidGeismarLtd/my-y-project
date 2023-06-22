require 'rails_helper'

RSpec.describe Stripe::CreateUpdateProductService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
    end
    let!(:shop) { create(:shop, account:) }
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

    context 'creates product on stripe' do
      let(:stripe_live_product_id) { nil }
      let(:stripe_test_product_id) { nil }
      it 'creates a test and live product on stripe' do
        subject
        expect(Stripe::Product).to have_received(:create).exactly(2).times
        # %w[STRIPE_PLATFORM_TEST_SECRET_KEY STRIPE_PLATFORM_SECRET_KEY].each do |env_key|
        #   expect(Stripe::Product).to have_received(:create).with(
        #     {
        #       name: 'stripe_product_name',
        #       description: 'stripe_product_description',
        #       images: ['https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'],
        #       url: 'http://random.lvh.me/fr/products/formation-1'
        #     },
        #     {
        #       api_key: ENV.fetch(env_key, nil),
        #       stripe_account: 'acct_1IsyEcKKjaxwtHS6'
        #     }
        #   )
        # end
      end

      it 'sets the stripe_live_product_id and stripe_test_product_idcolumn in product' do
        subject
        expect(product.stripe_live_product_id).to eq('stripe_product_id')
        expect(product.stripe_test_product_id).to eq('stripe_product_id')
      end
    end

    context 'updates product on stripe' do
      let(:stripe_live_product_id) { 'stripe_live_product_id' }
      let(:stripe_test_product_id) { 'stripe_test_product_id' }
      it 'updates the live product on stripe' do
        subject
        expect(Stripe::Product).to have_received(:update).exactly(2).times
        # %w[test live].each do |mode|
        #   expect(Stripe::Product).to have_received(:update).with(
        #     "stripe_#{mode}_product_id",
        #     {
        #       name: 'stripe_product_name',
        #       description: 'stripe_product_description',
        #       images: ['https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'],
        #       url: 'http://random.lvh.me/fr/products/formation-1'
        #     },
        #     {
        #       api_key: ENV.fetch(mode == 'live' ? 'STRIPE_PLATFORM_SECRET_KEY' : 'STRIPE_PLATFORM_TEST_SECRET_KEY',
        #                          nil),
        #       stripe_account: 'acct_1IsyEcKKjaxwtHS6'
        #     }
        #   )
        # end
      end
    end
  end
end
