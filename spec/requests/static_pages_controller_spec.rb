require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'CartsController', type: :request do
  include_context 'requests_context'
  %w[select_account thank_you contact terms maintenance privacy_policy].each do |static_page_action|
    it "#{static_page_action} renders a 200" do
      create_page(static_page_action, account)
      get url_for(controller: 'static_pages', action: static_page_action, locale: I18n.locale)
      expect(response).to have_http_status(:success)
    end
  end
end
