require 'rails_helper'
require 'spec_helper'

# todo
describe 'registrations/registration.html.erb' do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
  end
  let(:product) { create(:product, :published, account:) }

  let(:organization) { create(:organization, account:) }

  let(:registration) do
    create(:registration, organization:, organization_credit:, access_status: 'granted', account:, product:)
  end

  # to do all the other scenarios

  context 'with swappable credit' do
    let(:organization_credit) { create(:organization_credit, :swappable, organization:, account:) }
    it 'renders the swap button' do
      render partial: 'registrations/registration', locals: { registration: }
      expect(rendered).to have_text(I18n.t('views.registration.swap_button.granted'))
    end
  end
end
