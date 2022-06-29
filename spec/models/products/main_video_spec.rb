require 'rails_helper'

RSpec.describe 'Product - :main_video', type: :model do
  let(:account) { create(:account, :with_global_config, :with_shop) }

  let(:product) do
    build(
      :product,
      :with_program,
      price_cents: 1000,
      account: account,
      main_video: main_video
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

    context 'with a correct value with correct params' do
      let(:main_video) { 'https://www.youtube.com/embed/uo4-23nznRU?start=161' }
      it 'is valid' do
        expect(product).to be_valid
      end
    end

    xcontext 'with a correct value with incorrect params' do
      # TODO? we could strip undesirable params during validation to prevent
      # breaking the embedded iframe
      let(:main_video) { 'https://www.youtube.com/embed/uo4-23nznRU?t=161s&foo=bar' }
      it 'is valid' do
        expect(product).not_to be_valid
      end
    end
  end
end
