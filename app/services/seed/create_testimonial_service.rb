module Seed
  class CreateTestimonialService < CreateDependencyService
    def model_klass
      Testimonial
    end

    def validate_data(data)
      data.merge({
                   learner_title_fr: data[:learner_title_fr][0..49],
                   learner_title_en: data[:learner_title_en][0..49],
                   content_fr: data[:content_fr][0..219],
                   content_en: data[:content_en][0..219]
                 })
    end

    def fetch_data_from_openai
      # Define the futures
      learner_title_fr_future = if language_codes.include?(:fr)
                                  Concurrent::Future.execute do
                                    OpenaiContentGenerationService.call(
                                      prompt: I18n.t('prompts.testimonial.learner_title', context:, locale: :fr),
                                      language: :fr,
                                      max_character: 49
                                    )
                                  end
                                end

      content_fr_future = if language_codes.include?(:fr)
                            Concurrent::Future.execute do
                              OpenaiContentGenerationService.call(
                                prompt: I18n.t('prompts.testimonial.content', context:, locale: :fr),
                                max_character: 219,
                                language: :fr
                              )
                            end
                          end

      # in english
      learner_title_en_future = if language_codes.include?(:en)
                                  Concurrent::Future.execute do
                                    OpenaiContentGenerationService.call(
                                      prompt: I18n.t('prompts.testimonial.learner_title', context:, locale: :en),
                                      language: :en,
                                      max_character: 49
                                    )
                                  end
                                end

      content_en_future = if language_codes.include?(:en)
                            Concurrent::Future.execute do
                              OpenaiContentGenerationService.call(
                                prompt: I18n.t('prompts.testimonial.content', context:, locale: :en),
                                max_character: 219,
                                language: :en
                              )
                            end
                          end

      # Wait for all futures to complete and retrieve their values
      {
        learner_title_fr: learner_title_fr_future&.value!,
        learner_title_en: learner_title_en_future&.value!,
        content_fr: content_fr_future&.value!,
        content_en: content_en_future&.value!
      }
    end
  end
end
