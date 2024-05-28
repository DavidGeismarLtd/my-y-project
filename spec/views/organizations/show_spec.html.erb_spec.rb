require 'rails_helper'
require 'spec_helper'

# todo
describe 'organizations/show.html.erb', skip: 'skip' do
  pending 'Marking all tests as pending'

  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
  end

  let(:organization) { create(:organization, account:) }

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    I18n.locale = :fr
    # apply this to all view spec
    view.class.class_eval do
      include ViewMethodsMock
    end
    allow(view).to receive(:skills).and_return([])
    allow(view).to receive(:languages).and_return([])
    allow(view).to receive(:categories).and_return([])
    allow(view).to receive(:organization).and_return(organization)
    allow(view).to receive(:current_user).and_return(double(email: 'random@gmail.com'))
    allow(view).to receive(:products_available_for_registrations).and_return([])
  end

  context 'with universal credits' do
    let!(:universal_credit) { create_list(:organization_credit, 17, :universal, organization:, account:) }
    it 'renders the universal credits count' do
      render
      expect(rendered).to have_text('Crédits universels')
      expect(rendered).to have_text('17')
    end
  end
end
