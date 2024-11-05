require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.feature 'admin functionality' do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  describe 'admin loggin in' do
    let!(:admin) do
      create(:manager, email: "admin@#{account.subdomain}.com", account:)
    end
    let(:admin_config) do
      {
        skill: {
          actions: %i[create edit delete show index]
        }
        # products: {
        #   actions: %i[create edit delete show index]
        # },
        # authors: {
        #   actions: %i[create edit delete show index]
        # },
        # arguments: {
        #   actions: %i[create edit delete show index]
        # },
        # testimonials: {
        #   actions: %i[create edit delete show index]
        # },
        # frequently_asked_questions: {
        #   actions: %i[create edit delete show index]
        # },
        # categories: {
        #   actions: %i[create edit delete show index]
        # },
        # tickets: {
        #   actions: %i[create edit delete show index]
        # },
        # organizations: {
        #   actions: %i[create edit delete show index]
        # },
        # customers: {
        #   actions: %i[show index]
        # },
        # payment_transactions: {
        #   actions: %i[show index export]
        # },
        # registrations: {
        #   actions: %i[show index export]
        # }
        # registrations: {
        #   actions: %i[show index edit]
        # },
        # managers: {
        #   actions: %i[create edit delete show index]
        # },
        # pages: {
        #   actions: %i[show index edit]
        # },
        # styles: {
        #   actions: %i[show index edit]
        # },
        # global_configs: {
        #   actions: %i[show index edit]
        # }
      }
    end
    scenario 'admin logs in' do
      admin_can_login
      # admin_config.each do |resource, resource_config|
      #   admin_visits_page_and_performs_checks(resource, resource_config)
      # end
    end

    def admin_can_login
      I18n.locale = :fr
      visit new_user_session_path

      fill_in 'user[email]', with: admin.email
      fill_in 'user[password]', with: 'password'
      find('input[type="submit"]').click

      expect(current_path).to eq('/admin')
      # binding.pry
      expect(page).to have_content(I18n.t('devise.sessions.signed_in'))
    end

    def admin_visits_page_and_performs_checks(resource, resource_config)
      click_on I18n.t("activerecord.models.#{resource}.other")
      resource_config[:actions].each do |action|
        expect(page).to have_content(action.to_s.humanize)
      end
    end
  end
end
