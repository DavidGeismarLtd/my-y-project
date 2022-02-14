# frozen_string_literal: true

require 'rails_helper'

describe SingleSignOn::RedirectService do
  let(:global_config) { account.global_config }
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

  subject do
    described_class.redirect_url(resource)
  end

  it 'returns a redirect url ' do
    expect(subject).to start_with(global_config.lms_base_url)
  end

  it 'with a jwt token' do
    expect(subject).to match(/&jwt=/)
  end

  it 'should include company id' do
    expect(subject).to match(global_config.learning_company_id)
  end
end
