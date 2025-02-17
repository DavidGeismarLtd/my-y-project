require 'rails_helper'

RSpec.describe Stripe::Quotes::BuildParamsService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:quote) { create(:quote, account:, user:) }
  let(:stripe_mode) { :test }
  let(:service) { described_class.new(quote:, stripe_mode:) }

  describe '#call' do
    subject { service.call }

    before do
      allow(Stripe::BuildLineItemsService).to receive(:call).and_return(line_items)
      allow(Stripe::BuildProductsMetadataService).to receive(:call).and_return(products_metadata)
      allow(Stripe::FindOrCreateCustomerService).to receive(:call).and_return(customer)
    end

    let(:line_items) do
      [
        {
          product_id: 1,
          learning_item_global_id: 'global_id_1',
          quantity: 2
        },
        {
          product_id: 2,
          learning_item_global_id: 'global_id_2',
          quantity: 1
        }
      ]
    end

    let(:products_metadata) do
      [
        {
          product_id: 1,
          learning_item_global_id: 'some_global_id',
          quantity: 2
        }
      ].to_json
    end

    let(:customer) { { id: 'cus_12345' } }

    it 'returns the correct customer' do
      expect(subject[:customer]).to eq(customer)
    end

    it 'returns the correct line items' do
      expect(subject[:line_items]).to eq(line_items)
    end

    it 'returns the correct metadata' do
      expect(subject[:metadata]).to eq(
        {
          quote_id: quote.id,
          account_id: quote.account.id,
          user_locale: I18n.locale,
          user_id: quote.user.id,
          products: products_metadata,
          currency: "eur"
        }
      )
    end
  end
end
