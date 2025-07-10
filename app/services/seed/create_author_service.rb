module Seed
  class CreateAuthorService < CreateDependencyService
    def model_klass
      Author
    end

    def identifier_attr
      :email
    end

    def image_method
      :avatar
    end

    def validate_data(data)
      data.merge({
                   bio_fr: data[:bio_fr][0..299],
                   bio_en: data[:bio_en][0..299],
                   headline_fr: data[:headline_fr][0..29],
                   headline_en: data[:headline_en][0..29]
                 })
    end

    def fetch_data_from_openai
      # Define the futures
      bio_fr_future = if language_codes.include?(:fr)
                        Concurrent::Future.execute do
                          OpenaiContentGenerationService.call(
                            prompt: I18n.t('prompts.authors.bio', context:, locale: :fr),
                            language: :fr,
                            max_character: 300
                          )
                        end
                      end

      bio_en_future = if language_codes.include?(:en)
                        Concurrent::Future.execute do
                          OpenaiContentGenerationService.call(
                            prompt: I18n.t('prompts.authors.bio', context:, locale: :en),
                            language: :en,
                            max_character: 300
                          )
                        end
                      end

      headline_fr_future = if language_codes.include?(:fr)
                             Concurrent::Future.execute do
                               OpenaiContentGenerationService.call(
                                 prompt: I18n.t('prompts.authors.headline', context:, locale: :fr),
                                 max_character: 29,
                                 language: :fr
                               )
                             end
                           end

      headline_en_future = if language_codes.include?(:en)
                             Concurrent::Future.execute do
                               OpenaiContentGenerationService.call(
                                 prompt: I18n.t('prompts.authors.headline', context:, locale: :en),
                                 max_character: 29,
                                 language: :en
                               )
                             end
                           end
      # Wait for all futures to complete and retrieve their values
      {
        bio_fr: bio_fr_future&.value!,
        headline_fr: headline_fr_future&.value!,
        bio_en: bio_en_future&.value!,
        headline_en: headline_en_future&.value!
      }
    end
  end
end
