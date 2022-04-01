# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit catalog', type: :feature do
  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_app_style,
      :with_shop,
      subdomain: 'test-program'
    )
  end

  let(:global_config) do
    create(
      :global_config,
      account: account
    )
  end

  let(:french) { create(:language, code: 'fr') }
  let(:english) { create(:language, code: 'en') }

  let!(:global_configs_languages_fr) do
    create(
      :global_configs_language,
      global_config: global_config,
      language: french
    )
  end

  let!(:global_configs_languages_en) do
    create(
      :global_configs_language,
      global_config: global_config,
      language: english
    )
  end

  let(:author) do
    create(
      :author,
      account: account
    )
  end

  before do
    ActsAsTenant.current_tenant = account

    create_page('all', account)
    create_page('catalogue', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-program.lvh.me'
  end

  context 'with published programs with no product' do
    it 'displays 0 programs' do
      create_list(
        :program,
        5,
        :published,
        account: account,
        author: author
      )
      visit '/programs'
      expect(page).to have_css('.small-card', count: 5)
    end
  end

  context 'with draft programs with product' do
    it 'displays 0 programs' do
      create_list(
        :program,
        5,
        :draft,
        :with_product,
        account: account,
        author: author
      )
      visit '/programs'
      expect(page).to have_css('.small-card', count: 0)
    end
  end

  context 'with 5 published programs each with a product' do
    context 'when 5 programs show in all locales' do
      it 'displays 5 programs' do
        create_list(
          :program,
          5,
          :published,
          :with_product,
          account: account,
          author: author
        )
        visit '/programs'
        expect(page).to have_css('.small-card', count: 5)
        expect(page).to have_content('Formation 1')
        expect(page).to have_content('Formation 2')
        expect(page).to have_content('Formation 3')
        expect(page).to have_content('Formation 4')
        expect(page).to have_content('Formation 5')
      end
    end

    context 'when 1 program is not available in the current locale and has only_show_in_available_languages' do
      let(:program_visible_in_fr) do
        create(
          :program,
          :published,
          :with_product,
          :only_show_in_available_languages,
          account: account,
          author: author
        )
      end
      it 'displays 4 programs' do
        create_list(
          :program,
          4,
          :published,
          :with_product,
          account: account,
          author: author
        )
        create(
          :languages_program,
          program: program_visible_in_fr,
          language: french
        )
        visit 'en/programs'
        expect(page).to have_css('.small-card', count: 4)
      end
    end

    context 'when 1 program set as visible in the current locale and has only_show_in_available_languages' do
      let(:program_visible_in_fr) do
        create(
          :program,
          :published,
          :with_product,
          :only_show_in_available_languages,
          account: account,
          author: author
        )
      end
      it 'displays 4 programs' do
        create_list(
          :program,
          4,
          :published,
          :with_product,
          account: account,
          author: author
        )
        create(
          :languages_program,
          program: program_visible_in_fr,
          language: french
        )
        visit 'fr/programs'
        expect(page).to have_css('.small-card', count: 5)
      end
    end
  end
  # end
end
