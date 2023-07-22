require 'rails_helper'
require_relative '../shared_context'

RSpec.describe ApplicationController, type: :request do
  include_context 'requests_context'
  describe '#set_currency' do
    context 'when session currency is blank' do
      before do
        set_session("tenant_#{account.id}_currency" => nil)
        get 'http://subdomain.lvh.me:3000/fr'
      end

      it 'sets the session currency to the default currency code' do
        expect(session["tenant_#{account.id}_currency"]).to eq('EUR')
      end
    end

    context 'when session currency is already set' do
      before do
        set_session("tenant_#{account.id}_currency" => 'USD')
        get 'http://subdomain.lvh.me:3000/fr'
      end

      it 'does not change the session currency' do
        expect(session["tenant_#{account.id}_currency"]).to eq('USD')
      end
    end
  end
end
