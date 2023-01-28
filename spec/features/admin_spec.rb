require 'rails_helper'

RSpec.feature 'admin functionality' do
  let!(:account) do
    create(
      :account,
      :with_app_style,
      :with_global_config_en,
      :with_fr_language,
      :with_en_language,
      :with_active_premium_plan,
      :with_shop,
      subdomain: 'test-program'
    )
  end
  let!(:account_owner) do
    owner = create(:account_owner, account_id: account.id)
    account.account_owner = owner
    account.save!
    owner
  end
  let!(:all_page) do
    create_page('all', account)
  end
  let!(:catalogue) do
    create_page('catalogue', account)
  end

  before do
    ActsAsTenant.current_tenant = account
    I18n.locale = :en
    Capybara.app_host = 'http://test-program.lvh.me'
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
  end

  describe 'admin loggin in' do
    let!(:shop) { create(:shop, account:) }
    let!(:program) { create(:program, :with_product, account:) }
    let!(:products) { program.products }
    let!(:group) { create(:group, account:) }
    let!(:group_item) { create(:group_item, account:, group:, item: program) }
    let(:admin) do
      create(:manager, email: "admin@#{account.subdomain}.com")
    end

    scenario 'admin logs in' do
      admin_can_login
      admin_visits_programs_page
      # NOTE: Should this be disabled?
      # admin_visits_group_automation
      admin_visits_products_page
      admin_visits_facilitators_page
      admin_visits_selling_points_page
      admin_visits_categories_page
      admin_visits_organizations_page
      admin_visits_skills_page
      admin_visits_requests_page
      admin_visits_admin_page
      admin_visits_customers_page
      admin_visits_payment_transactions_page
      admin_visits_pages_page
      admin_visits_general_configuration_page
      admin_visits_design_settings_page
      admin_visits_billing_page
    end

    def admin_can_login
      visit new_user_session_path

      fill_in 'Email', with: admin.email
      fill_in 'Password', with: 'password'
      click_button 'Login'

      expect(current_path).to eq('/admin')
      expect(page).to have_content('Signed in successfully.')
    end

    def admin_visits_organizations_page
      click_on 'Organizations'
      expect(page).to have_content('Organizations')
    end

    def admin_visits_programs_page
      click_on 'Programs'
      expect(page).to have_content('Programs')
    end

    def admin_visits_shops_page
      click_on 'Shops'
      expect(page).to have_content('Shops')
      expect(page).to have_content('Currency')
      expect(page).to have_content(shop.currency)
    end

    def admin_visits_group_automation
      click_on 'Group Automations'
      expect(page).to have_content('Group Automations')
      expect(page).to have_content(program.lms_name)
    end

    def admin_visits_categories_page
      click_on 'Categories'
      expect(page).to have_content('Categories')
    end

    def admin_visits_products_page
      click_on 'Products'

      expect(page).to have_content('Products')
      # NOTE: Why doesn't this work?
      # expect(page).to have_content(products.first.item.yunoo_title)
      expect(page).to have_content(program.lms_name)
    end

    def admin_visits_facilitators_page
      click_on 'Facilitators'
      expect(page).to have_content('Facilitators')
      # TODO: Add spec for author here?
    end

    def admin_visits_selling_points_page
      click_on 'Selling points'
      expect(page).to have_content('Selling points')
    end

    def admin_visits_skills_page
      click_on 'Skills'
      expect(page).to have_content('Skills')
    end

    def admin_visits_requests_page
      click_on 'Requests'
      expect(page).to have_content('Requests')
    end

    def admin_visits_admin_page
      click_on 'Admins'
      expect(page).to have_content('Admins')
      expect(page).to have_content(admin.email)
    end

    def admin_visits_payment_transactions_page
      click_on 'Payments'
      expect(page).to have_content('Payments')
    end

    def admin_visits_customers_page
      click_on 'Customers'
      expect(page).to have_content('Customers')
    end

    def admin_visits_pages_page
      click_on 'Pages'
      expect(page).to have_content('Pages')
      expect(page).to have_content('catalogue')
      expect(page).to have_content(catalogue['catalogue']['description'])
    end

    def admin_visits_general_configuration_page
      click_on 'General Configuration'
      expect(page).to have_content('General Configuration')
      expect(page).to have_content(account_owner.email)
      # expect(page).to have_content(account.email)
      expect(page).to have_content(account.subdomain)
    end

    def admin_visits_design_settings_page
      click_on 'Design settings'
      expect(page).to have_content('Design settings')
      expect(page).to have_content('App Logo')
      expect(page).to have_content('Base Text Color')
    end

    def admin_visits_billing_page
      click_on 'Billing Details'
      expect(page).to have_content('Billing Details')
    end
  end
end
