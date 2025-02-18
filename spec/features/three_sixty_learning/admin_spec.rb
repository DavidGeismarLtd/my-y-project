require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.feature 'admin functionality' do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  describe 'admin loggin in' do
    let!(:admin) do
      create(:manager, email: "admin@#{account.subdomain}.com", account:)
    end
    scenario 'admin logs in' do
      admin_can_login
      # admin_visits_programs_page
      # NOTE: Should this be disabled?
      # admin_visits_group_automation
      # admin_visits_products_page
      # admin_visits_facilitators_page
      # admin_visits_selling_points_page
      # admin_visits_categories_page
      # admin_visits_organizations_page
      # admin_visits_skills_page
      # admin_visits_requests_page
      # admin_visits_admin_page
      # admin_visits_customers_page
      # admin_visits_payment_transactions_page
      # admin_visits_pages_page
      # admin_visits_general_configuration_page
      # admin_visits_design_settings_page
      # admin_visits_billing_page
    end

    def admin_can_login
      visit new_user_session_path(locale: 'fr')

      fill_in 'user[email]', with: admin.email
      fill_in 'user[password]', with: 'password'
      find('input[type="submit"]').click

      expect(current_path).to eq('/admin')
      expect(page).to have_content('vous êtes bien connecté')
    end

    def admin_visits_organizations_page
      click_on 'Organisations'
      expect(page).to have_content('Organisations')
    end

    def admin_visits_programs_page
      click_on 'Parcours'
      expect(page).to have_content('Parcours')
    end

    def admin_visits_shops_page
      click_on 'Boutiques'
      expect(page).to have_content('Boutiques')
      expect(page).to have_content('Devise')
      expect(page).to have_content(account.default_currency_code)
    end

    def admin_visits_group_automation
      click_on 'Automatisation Groupes'
      expect(page).to have_content('Automatisation Groupes')
      expect(page).to have_content(program.lms_name)
    end

    def admin_visits_categories_page
      click_on 'Catégories'
      expect(page).to have_content('Catégories')
    end

    def admin_visits_products_page
      click_on 'Produits'

      expect(page).to have_content('Produits')
      # NOTE: Why doesn't this work?
      # expect(page).to have_content(products.first.item.yunoo_title)
      # expect(page).to have_content(program.lms_name)
    end

    def admin_visits_facilitators_page
      click_on 'Formateurs'
      expect(page).to have_content('Formateurs')
      # TODO: Add spec for author here?
    end

    def admin_visits_selling_points_page
      click_on 'Arguments'
      expect(page).to have_content('Arguments')
    end

    def admin_visits_skills_page
      click_on 'Compétences'
      expect(page).to have_content('Compétences')
    end

    def admin_visits_requests_page
      click_on 'Demandes'
      expect(page).to have_content('Demandes')
    end

    def admin_visits_admin_page
      click_on 'Managers'
      expect(page).to have_content('Managers')
      expect(page).to have_content(admin.email)
    end

    def admin_visits_payment_transactions_page
      click_on 'Payments'
      expect(page).to have_content('Payments')
    end

    def admin_visits_customers_page
      click_on 'Clients'
      expect(page).to have_content('Clients')
    end

    def admin_visits_pages_page
      click_on 'Pages'
      expect(page).to have_content('Pages')
      expect(page).to have_content('catalogue')
      expect(page).to have_content(catalogue['catalogue']['description'])
    end

    def admin_visits_general_configuration_page
      click_on 'Configuration globale'
      expect(page).to have_content('Configuration globale')
      expect(page).to have_content(account_owner.email)
      # expect(page).to have_content(account.email)
      expect(page).to have_content(account.subdomain)
    end

    def admin_visits_design_settings_page
      click_on 'Design'
      expect(page).to have_content('Design')
      expect(page).to have_content('App Logo')
      expect(page).to have_content('Base Text Color')
    end

    def admin_visits_billing_page
      click_on 'Détails de facturation'
      expect(page).to have_content('Détails de facturation')
    end
  end
end
