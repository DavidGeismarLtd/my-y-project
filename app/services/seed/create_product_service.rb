module Seed
  class CreateProductService < ApplicationService
    attr_accessor :product_data, :openai, :sync_stripe, :context

    def initialize(product_data:, openai:, sync_stripe: false, context: nil)
      self.product_data = product_data
      self.openai = openai
      self.sync_stripe = sync_stripe
      self.context = context
    end

    def call
      product_data.merge!(fetch_product_data_from_openai) if openai && context.present?

      product = Product.new(product_data)
      product.skip_sync_stripe = !sync_stripe
      product.save!
      product
    end

    def fetch_product_data_from_openai
      # Define the futures
      description_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.description', context:,
                                                                                           locale: :fr))
      end

      # description_en_future = Concurrent::Future.execute do
      #   OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.description', context: context, locale: :en))
      # end

      yunoo_title_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.yunoo_title', context:,
                                                                                           locale: :fr))
      end

      yunoo_title_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.yunoo_title', context:,
                                                                                           locale: :en))
      end

      short_description_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.short_description', context:,
                                                                                                 locale: :en))
      end

      # goals_en_future = Concurrent::Future.execute do
      #   OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.goals', context: context, locale: :en))
      # end

      goals_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.goals', context:, locale: :fr))
      end

      prerequisites_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.prerequisites', context:,
                                                                                             locale: :fr))
      end

      # prerequisites_en_future = Concurrent::Future.execute do
      #   OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.prerequisites', context: context, locale: :en))
      # end

      headline_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.headline', context:, locale: :fr))
      end

      # headline_en_future = Concurrent::Future.execute do
      #   OpenaiContentGenerationService.call(prompt: I18n.t('prompts.products.headline', context: context, locale: :en))
      # end

      # Wait for all futures to complete and retrieve their values
      {
        description_fr: description_fr_future.value!,
        # description_en: description_en_future.value!,
        yunoo_title_fr: yunoo_title_fr_future.value!,
        # yunoo_title_en: yunoo_title_en_future.value!,
        short_description: short_description_future.value!,
        # goals_en: goals_en_future.value!,
        goals_fr: goals_fr_future.value!,
        prerequisites_fr: prerequisites_fr_future.value!,
        # prerequisites_en: prerequisites_en_future.value!,
        headline_fr: headline_fr_future.value!
      }
    end
  end
end
