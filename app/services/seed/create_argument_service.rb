module Seed
  class CreateArgumentService < CreateDependencyService
    def model_klass
      Argument
    end

    def fetch_data_from_openai
      # Define the futures
      description_fr_future = if language_codes.include?(:fr)
                                Concurrent::Future.execute do
                                  OpenaiContentGenerationService.call(
                                    prompt: I18n.t('prompts.arguments.description', context:, locale: :fr),
                                    max_character: 39,
                                    language: :fr
                                  )
                                end
                              end

      description_en_future = if language_codes.include?(:en)
                                Concurrent::Future.execute do
                                  OpenaiContentGenerationService.call(
                                    prompt: I18n.t('prompts.arguments.description', context:, locale: :en),
                                    max_character: 39,
                                    language: :en
                                  )
                                end
                              end

      # Wait for all futures to complete and retrieve their values
      {
        description_fr: description_fr_future&.value!,
        description_en: description_en_future&.value!
      }
    end

    def validate_data(data)
      data.merge({
                   description_en: data[:description_en][0..39],
                   description_fr: data[:description_fr][0..39]
                 })
    end
  end
end
