require Rails.root.join('lib/maglev_legacy_site_importer').to_s

module Seed
  class CreatePagesAndFieldsService < ApplicationService
    attr_accessor :account, :with_open_ai, :industry, :language_codes, :maglev_theme

    def initialize(account:, language_codes:, with_open_ai: false, industry: nil, maglev_theme: nil)
      self.account = account
      self.with_open_ai = with_open_ai
      self.industry = industry
      self.language_codes = language_codes.map(&:to_sym)
      self.maglev_theme = maglev_theme
    end

    def call
      editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
      editables = YAML.safe_load(File.open(editable_config_path.to_s))

      editables['pages'].each do |page_name, page_config|
        page = account.pages.find_or_create_by(name: page_name) do |current_page|
          current_page.description = page_config['description_en']
          # current_page.description_en = page_config['description_en']
          current_page.kind = page_config['kind']
          current_page.meta_description_fr = page_config['meta_description_fr']
          current_page.meta_description_en = page_config['meta_description_en']
          current_page.og_description_fr = page_config['og_description_fr']
          current_page.og_description_en = page_config['og_description_en']
          current_page.seo_title_en = page_config['seo_title_en']
          current_page.seo_title_fr = page_config['seo_title_fr']
          current_page.og_title_fr = page_config['og_title_fr']
          current_page.og_title_en = page_config['og_title_en']
        end
        page_config['fields'].each do |field_name, field_config|
          Seed::CreateEditableFieldJob.perform_later(
            account_id: account.id,
            page_id: page.id,
            with_open_ai:,
            field_name:,
            field_config:,
            industry:,
            language_codes:
          )
        end
      end
      create_maglev_site if maglev_theme
    end

    private

    def create_maglev_site
      ActiveRecord::Base.transaction do
        # 1. Generate the Maglev site
        # need to define a locale var here
        local_account = account
        Maglev::Pro::GenerateSite.call(
          siteable: account,
          theme_id: 'classic',
          preset_id: 'import',
          name: "#{account.name}'s site",
          domain: account.full_domain,
          locales: account.languages.map do |language|
            Maglev::Site::Locale.new(label: language.name.capitalize, prefix: language.code)
          end.sort_by { |language| language.prefix == account.default_language_code ? 0 : 1 },
          interpolator_context: {
            account: account.slice(:name, :human_name, :email),
            legacy_pages: MaglevLegacySiteImporter::PagesDrop.new(account),
            legacy_app_style: MaglevLegacySiteImporter::StyleDrop.new(account),
            legacy_global_config: MaglevLegacySiteImporter::ConfigDrop.new(account),
            assets: ->(site) { MaglevLegacySiteImporter::Assets.new(local_account, site).upload! }
          }
        )

        # 2. Copy the favicon
        if account.app_style.app_favicon.attached?
          config = account.global_config
          config.favicon.attach account.app_style.app_favicon.blob
          config.save!
        end
      end
    end
  end
end
