module Seed
  class CreateSkillsService < ApplicationService
    attr_accessor :account_id, :openai, :context, :industry

    def initialize(account_id:, openai:, context:, industry:)
      self.account_id = account_id
      self.openai = openai
      self.context = context
      self.industry = industry
    end

    def call
      skills_data.each do |skill_data|
        ::Seed::CreateSkillService.call(
          skill_data:,
          account_id:,
          openai:,
          context:,
          industry:
        )
      end
    end

    def skills_data
      # fetch skills from the product_base.yml
      file = Rails.root.join('app', 'demo_data', 'base_products.yml')
      data = YAML.load_file(file)
      # Extract the skills
      skills = []

      data.each do |item|
        next unless item['skills']

        item['skills'].each do |testimonial|
          skills << testimonial
        end
      end

      skills.uniq { |arg| arg['identifier'] }
    end
  end
end
