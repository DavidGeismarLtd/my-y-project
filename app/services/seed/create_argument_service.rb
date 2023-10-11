module Seed
  class CreateArgumentService < CreateDependencyService
    def model_klass
      Argument
    end

    def fetch_data_from_openai
      # Define the futures
      description_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.arguments.description', context:, locale: :fr),
          max_character: 39,
          language: :fr
        )
      end

      description_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.arguments.description', context:, locale: :en),
          max_character: 39,
          language: :en
        )
      end

      # Wait for all futures to complete and retrieve their values
      {
        description_fr: description_fr_future.value!
      }
    end
  end
end
