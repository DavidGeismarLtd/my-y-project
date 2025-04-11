require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.describe 'Visit product page', type: :feature do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  {
    select_account: 'Please select the type of account you wish to create',
    thank_you: 'Thank you',
    contact: 'Contact Us',
    terms: 'Terms and conditions',
    maintenance: 'Maintenance Ongoing',
    privacy_policy: 'Privacy policy'
  }.each do |static_page_action, expected_text|
    it "#{static_page_action} renders the right page with right content" do
      create_page(static_page_action.to_s, account)
      visit url_for(locale: 'en', controller: 'static_pages', action: static_page_action, subdomain: 'subdomain',
                    domain: 'lvh.me')
      expect(page).to have_content(expected_text)
    end
  end
end
