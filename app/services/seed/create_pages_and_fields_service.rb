module Seed
  class CreatePagesAndFieldsService < ApplicationService
    attr_accessor :account, :with_open_ai, :industry, :language_codes

    def initialize(account:, language_codes:, with_open_ai: false, industry: nil)
      self.account = account
      self.with_open_ai = with_open_ai
      self.industry = industry
      self.language_codes = language_codes.map(&:to_sym)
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
    end
  end
end
