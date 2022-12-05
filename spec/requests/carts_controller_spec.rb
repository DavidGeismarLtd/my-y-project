require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'CartsController', type: :request do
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

  let!(:enterprise_subscription) do
    create(
      :app_options_subscription,
      account:,
      app_option: enterprise_app_option
    )
  end

  let(:organization_owner) { create(:organization_owner) }

  it '#add' do
  end
  it '#reset' do
  end
  it '#remove' do
  end
  it '#show' do
  end
end
