require 'rails_helper'
require_relative '../shared_context'

RSpec.describe ApplicationController, type: :request do
  include_context 'requests_context'

  describe '#switch_currency' do
    context 'when currency is provided in params' do
      before do
        set_session("tenant_#{account.id}_currency" => 'EUR')
        get 'http://subdomain.lvh.me:3000/switch-currency/USD'
      end

      it 'sets the session currency to the provided currency' do
        expect(session["tenant_#{account.id}_currency"]).to eq('USD')
      end

      it 'redirects to the correct URL with selected locale' do
        expect(response).to redirect_to('/fr')
      end
    end

    context 'when currency provided is not an accepted currency' do
      before do
        get 'http://subdomain.lvh.me:3000/switch-currency/YTD'
      end

      it 'sets the session currency to the default currency code' do
        expect(session["tenant_#{account.id}_currency"]).to eq('EUR')
      end

      it 'redirects to the correct URL with selected locale' do
        expect(response).to redirect_to('/fr')
      end
    end
  end
end
