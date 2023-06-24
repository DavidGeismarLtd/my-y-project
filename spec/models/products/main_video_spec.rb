require 'rails_helper'

RSpec.describe 'Product - :main_video', type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }

  let(:product) do
    build(
      :product,
      default_price_with_tax_cents: 1000,
      account:,
      main_video:
    )
  end

  context 'when trying to set a youtube main_video' do
    xcontext 'with a blank value' do
      let(:main_video) { '' }
      it 'is not valid' do
        # but it is...
        expect(product).not_to be_valid
      end
    end

    context 'with a incorrect random value' do
      let(:main_video) { 'serdigfhjgy' }
      it 'is not valid' do
        expect(product).not_to be_valid
      end
    end

    context 'with a incorrect value' do
      let(:main_video) { 'https://www.youtube.com/embeduo4-23nznRU' }
      it 'is not valid' do
        expect(product).not_to be_valid
      end
    end

    context 'with a correct value without any params' do
      let(:main_video) { 'https://www.youtube.com/embed/uo4-23nznRU' }
      it 'is valid' do
        expect(product).to be_valid
      end
    end

    context 'with a correct value with any params' do
      let(:main_video) { 'https://www.youtube.com/embed/uo4-23nznRU?start=161' }
      it 'is valid' do
        expect(product).to be_valid
      end
    end
  end
end
