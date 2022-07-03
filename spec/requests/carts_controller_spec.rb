require 'rails_helper'

RSpec.describe 'CartsController', type: :request do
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

  let(:organization) do
    create(
      :organization,
      account: account,
      organization_owner_id: organization_owner.id
    )
  end

  let!(:enterprise_app_option) do
    create(:app_option, name: 'enterprise')
  end

  let!(:enterprise_subscription) do
    create(
      :app_options_subscription,
      account: account,
      app_option: enterprise_app_option
    )
  end

  let(:organization_owner) { create(:organization_owner) }

  before do
    ActsAsTenant.current_tenant = account
    create_page('all', account)
    create_page('catalogue', account)
  end

  it '#add' do
    post 'http://app.lvh.me:3000/organizations', params: {
      organization: {
        name: 'myorga',
        phone: 'O63738389339',
        learners_count: 'one',
        organization_owner_attributes: {
          first_name: 'David',
          last_name: 'GEISMAR',
          email: 'dageismar@gmail.com'
        }
      }
    }

    expect(response).to redirect_to(products_path)
    follow_redirect!

    expect(response).to render_template(:index)
    expect(response.body).to include(
      I18n.t('organizations_controller.create.success_message')
    )
  end
  it '#reset' do
  end
  it '#remove' do
  end
  it '#show' do
  end
end
