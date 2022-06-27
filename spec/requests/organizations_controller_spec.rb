require 'rails_helper'

RSpec.describe 'OrganizationsController', type: :request do
  it 'creates an organization' do
    post 'http://app.lvh.me:3000/organizations', params: {
      organization: {
        name: 'myorga',
        phone: 'O63738389339',
        learners_count: 2,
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
    expect(response.body).to include('Thank you for creating an enterprise account, you just need to check your email to finalize the creation of your account and start buying trainings for your team')
  end
end
