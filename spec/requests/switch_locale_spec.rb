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
    create(
      :program,
      :published,
      yunoo_title_en: 'English name',
      yunoo_title_fr: 'French name',
      description_fr: 'French description',
      # NOTE: French description is present by default. So, why doesn't it fallback?
      description_en: 'English description'
    )
  end

  let(:current_url) do
    I18n.with_locale(previous_locale) do
      CGI.escape "http://app.lvh.me:3000/#{previous_locale}/programs/#{program.slug}"
    end
  end

  let(:path) do
    "http://app.lvh.me:3000/switch_locale/#{locale}?current_url=#{current_url}"
  end

  before do
    create_page('all', account)
  end

  before { get path }

  context 'switching from :en -> :fr' do
    let(:previous_locale) { :en }
    let(:locale) { :fr }
    it 'redirects to correct path' do
      expect(response.status).to eq(302)
      follow_redirect!

      expect(request.path).to include('fr/programs/french-name')
    end
  end

  context 'switching from :fr -> :en' do
    let(:previous_locale) { :fr }
    let(:locale) { :en }

    it 'redirects to correct path' do
      expect(response.status).to eq(302)
      follow_redirect!

      expect(request.path).to include('en/programs/english-name')
    end
  end
end
