require 'rails_helper'

RSpec.describe 'OrganizationsController', type: :request do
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

  it '#create' do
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
  context 'with a signed in user' do
    before do
      sign_in organization_owner
    end
    it '#register_collaborator_to_learning_items' do
      post "http://app.lvh.me:3000/organizations/#{organization.id}/register-collaborator-to-learning-items", params: {
        register_collaborator_to_learning_items: {
          collaborator_id: 1,
          learning_item_global_product_ids: 'some-random-string'
        }
      }

      expect(response).to redirect_to(organization_path(organization))
      follow_redirect!

      expect(response).to render_template(:show)
      # need to escape special characters
      # expect(CGI.unescapeHTML(response.body)).to include(
      #   I18n.t('organizations_controller.register_collaborators_to_learning_item.notice_message')
      # )
    end

    it '#register_collaborators_to_learning_item' do
      post "http://app.lvh.me:3000/organizations/#{organization.id}/register-collaborators-to-learning-item", params: {
        register_collaborators_to_learning_item: {
          learning_item_global_id: 1,
          product_id: 1,
          collaborator_ids: [1, 2, 3]
        }
      }

      expect(response).to redirect_to(organization_path(organization))
      follow_redirect!

      expect(response).to render_template(:show)
      expect(response.body).to include(
        I18n.t('organizations_controller.register_collaborators_to_learning_item.notice_message')
      )
    end
  end
end
