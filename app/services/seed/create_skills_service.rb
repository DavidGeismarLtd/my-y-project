module Seed
  class CreateSkillsService < ApplicationService
    attr_accessor :account_id, :openai, :context, :industry, :language_codes, :data_folder

    def initialize(account_id:, openai:, context:, industry:, language_codes:, data_folder: 'demo_data')
      self.account_id = account_id
      self.openai = openai
      self.context = context
      self.industry = industry
      self.language_codes = language_codes
      self.data_folder = data_folder
    end

    def call
      skills_data.each do |skill_data|
        ::Seed::CreateSkillService.call(
          skill_data:,
          account_id:,
          openai:,
          context:,
          industry:,
          language_codes:
        )
      end
    end

    def skills_data
      # fetch skills from the product_base.yml
      file = Rails.root.join('app', data_folder, 'base_products.yml')
      data = YAML.load_file(file)
      # Extract the skills
      skills = []

      data.each do |item|
        next unless item['skills']

        item['skills'].each do |skill|
          skills << skill
        end
      end

      skills.uniq { |arg| arg['identifier'] }
    end
  end
end
