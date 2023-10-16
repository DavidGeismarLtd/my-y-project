module Seed
  class CreateEditableFieldService < ApplicationService
    attr_accessor :account, :with_open_ai, :industry, :field_config, :page, :field_name

    def initialize(account:, field_config:, page:, field_name:, with_open_ai: false, industry: nil)
      self.account = account
      self.with_open_ai = with_open_ai
      self.industry = industry
      self.field_config = field_config
      self.page = page
      self.field_name = field_name
    end

    def call
      EditableField.find_or_create_by(label: field_name, page:) do |current_field|
        current_field.account = account
        current_field.value_fr =  value_fr(field_config)
        current_field.value_en =  value_en(field_config)
        current_field.kind = field_config['kind']
      end
    end

    private

    def value_fr(field_config)
      if with_open_ai && field_config['max_characters'] && field_config['openai']
        OpenaiContentGenerationService.call(
          prompt: contextual_prompt(field_config['description_fr'], :fr),
          max_character: field_config['max_characters'],
          language: :fr
        )
      else
        field_config['value_fr']
      end
    end

    def value_en(field_config)
      if with_open_ai && field_config['max_characters']
        OpenaiContentGenerationService.call(
          prompt: contextual_prompt(field_config['description_en'], :en),
          max_character: field_config['max_characters'],
          language: :en
        )
      else
        field_config['value_en']
      end
    end

    def contextual_prompt(field_description, locale)
      I18n.t('prompts.pages.field', field_description:, locale:, industry:)
    end
  end
end
