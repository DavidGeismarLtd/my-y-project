require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'OrganizationsController', type: :request do
  include_context 'requests_context'
  let(:organization) do
    create(
      :organization,
      account:,
      organization_owner_id: organization_owner.id
    )
  end

  let!(:enterprise_app_option) do
    create(:app_option, name: 'enterprise')
  end

  let!(:app_options_subscription) do
    create(
      :app_options_subscription,
      app_option: enterprise_app_option,
      account:
    )
  end

  let(:organization_owner) { create(:organization_owner, account:) }
  before do
    create_page('all', account)
    create_page('catalogue', account)
    create_page('organization_new', account)
  end
  it '#create' do
    post 'http://subdomain.lvh.me:3000/organizations', params: {
      organization_form: {
        name: 'myorga',
        phone: 'O63738389339',
        learners_count: 'one',
        first_name: 'David',
        last_name: 'GEISMAR',
        email: 'dageismar@gmail.com',
        password: '123456789'
      }
    }

    expect(response).to redirect_to(root_path)
    follow_redirect!

    expect(response).to render_template(:index)
    expect(response.body).to include('Vous pouvez acheter dès maintenant acheter des formations pour vos équipes')
  end
end
