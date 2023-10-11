module Seed
  class CreateFrequentlyAskedQuestionService < CreateDependencyService
    def model_klass
      FrequentlyAskedQuestion
    end

    def fetch_data_from_openai
      # Define the futures
      yunoo_title_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.frequently_asked_questions.yunoo_title', context:, locale: :fr),
          language: :fr,
          max_character: 300
        )
      end

      content_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.frequently_asked_questions.content', context:, locale: :fr),
          language: :fr,
          max_character: 300
        )
      end

      # in english
      yunoo_title_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.frequently_asked_questions.yunoo_title', context:, locale: :en),
          language: :en,
          max_character: 150
        )
      end

      content_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.frequently_asked_questions.content', context:, locale: :en),
          language: :en,
          max_character: 150
        )
      end

      # Wait for all futures to complete and retrieve their values
      {
        yunoo_title_fr: yunoo_title_fr_future.value!,
        yunoo_title_en: yunoo_title_en_future.value!,
        content_fr: content_fr_future.value!,
        content_en: content_en_future.value!
      }
    end
  end
end
