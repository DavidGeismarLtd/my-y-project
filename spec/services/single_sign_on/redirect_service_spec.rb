# frozen_string_literal: true

require 'rails_helper'
describe SingleSignOn::RedirectService do
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program'
    )
  end
  let(:resource) { build(:user, account: account) }
  it 'returns a redirect url with a jwt token and the company id' do
    expect(
      described_class.redirect_url(resource)
    ).to start_with "#{ENV['LMS_BASE_URL']}discover?company=#{ENV['LEARNING_COMPANY_ID']}&jwt="
  end
end
