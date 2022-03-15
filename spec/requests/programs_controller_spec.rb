require 'rails_helper'

RSpec.describe ProgramsController do
  before { ActsAsTenant.current_tenant = account }

  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_app_style,
      :with_shop,
      subdomain: 'app'
    )
  end
  let!(:program) do
    create(
      :program,
      :published,
      :with_product,
      yunoo_title_en: 'English name',
      yunoo_title_fr: 'French name'
    )
  end

  before do
    create_page('all', account)
    create_page('catalogue', account)
  end

  describe 'it renders a program', wip: true do
    it 'renders the programs' do
      get "http://app.lvh.me:3000/programs/#{program.slug}"

      expect(response.body).to include(program.yunoo_title)

      expect(response.body).to include('dataLayer.push')
    end
  end
end
