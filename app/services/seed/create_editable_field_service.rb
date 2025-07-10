module Seed
  class CreateEditableFieldService < ApplicationService
    attr_accessor :account, :with_open_ai, :industry, :field_config, :page, :field_name, :language_codes

    def initialize(account:, field_config:, page:, field_name:, language_codes:, with_open_ai: false, industry: nil)
      self.account = account
      self.with_open_ai = with_open_ai
      self.industry = industry
      self.field_config = field_config
      self.page = page
      self.field_name = field_name
      self.language_codes = language_codes.map(&:to_sym)
    end

    def call
      EditableField.find_or_create_by(label: field_name, page:) do |current_field|
        current_field.account = account
        current_field.value_fr =  value_fr(field_config) if language_codes.include?(:fr)
        current_field.value_en =  value_en(field_config) if language_codes.include?(:en)
        current_field.kind = field_config['kind']
      end
    end

    private

    def value_fr(field_config)
      if with_open_ai && field_config['max_characters'] && field_config['openai']
        # log infos
        Rails.logger.info("Creating field with openai for account_id: #{account.id} with field_config: #{field_config}")
        OpenaiContentGenerationService.call(
          prompt: contextual_prompt(field_config['description_fr'], :fr),
          max_character: field_config['max_characters'],
          language: :fr,
          truncate: false
        )
      else
        field_config['value_fr']
      end
    end

    def value_en(field_config)
      if with_open_ai && field_config['max_characters'] && field_config['openai']
        OpenaiContentGenerationService.call(
          prompt: contextual_prompt(field_config['description_en'], :en),
          max_character: field_config['max_characters'],
          language: :en,
          truncate: false
        )
      else
        field_config['value_en']
      end
    end

    def contextual_prompt(field_description, locale)
      # log contextual prompt
      Rails.logger.info("Contextual prompt: #{field_description} | Locale: #{locale} | Industry: #{industry}")
      Rails.logger.info("Prompt: #{I18n.t('prompts.pages.field', field_description:, locale:, industry:)}")
      I18n.t('prompts.pages.field', field_description:, locale:, industry:)
    end
  end
end
