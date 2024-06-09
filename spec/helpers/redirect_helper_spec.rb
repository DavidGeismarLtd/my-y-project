# spec/helpers/redirect_helper_spec.rb
require 'rails_helper'

RSpec.describe RedirectHelper, type: :helper do
  describe '#url_with_selected_locale' do
    let(:path) { '/products/1' }
    let(:locale) { :fr }

    context 'when url is found' do
      before do
        allow(Rails.application.routes).to receive(:recognize_path).with(path).and_return({ controller: 'products',
                                                                                            action: 'show', id: '1' })
      end

      it 'returns the correct URL with selected locale' do
        product = double('Product', slug: 'product-slug')
        allow(Product).to receive_message_chain(:friendly, :find).and_return(product)

        url = helper.url_with_selected_locale(path, locale)

        expect(url).to include('/fr/products/product-slug')
      end
    end

    context 'when url is not found' do
      before do
        allow_any_instance_of(ActionDispatch::Routing::RouteSet).to receive(:recognize_path).with(path).and_raise(ActionController::UrlGenerationError)
      end
      it 'handles UrlGenerationError by returning the root path' do
        pending 'unable to mcok and raise for some reason, need to investigate further'
        url = helper.url_with_selected_locale(path, locale)

        expect(url).to eq(root_path(locale:))
      end
    end

    context 'when additional params are present' do
      let(:params) { ActionController::Parameters.new(skill_ids: [1, 2], language_ids: [3, 4]) }

      before do
        allow(helper).to receive(:params).and_return(params)
      end

      it 'includes additional params in the URL' do
        product = double('Product', slug: 'product-slug')
        allow(Product).to receive_message_chain(:friendly, :find).and_return(product)

        url = helper.url_with_selected_locale(path, locale)

        expect(url).to include('skill_ids%5B%5D=1')
        expect(url).to include('skill_ids%5B%5D=2')
        expect(url).to include('language_ids%5B%5D=3')
        expect(url).to include('language_ids%5B%5D=4')
      end
    end
  end
end
