require 'rails_helper'

RSpec.describe 'switch locale logic', type: :request do
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end

  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'app'
    )
  end
  let!(:program) do
    create(:program, :published, yunoo_title_en: 'English name', yunoo_title_fr: 'French name')
  end

  before do
    create_page('all', account)
  end

  let(:current_url) do
    I18n.with_locale(:en) do
      URI.escape "http://app.lvh.me:3000/en/programs/#{program.slug}"
    end
  end

  let(:path) do
    "http://app.lvh.me:3000/switch_locale/fr?current_url=#{current_url}"
  end

  before do
    get path
  end

  it 'returns' do
    expect(response.status).to eq(302)
    follow_redirect!

    I18n.with_locale(:fr) do
      expect(request.path).to include("/programs/#{program.slug}")
    end
  end
end
