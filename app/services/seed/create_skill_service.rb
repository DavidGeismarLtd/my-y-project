module Seed
  class CreateSkillService < CreateDependencyService
    def model_klass
      Skill
    end

    def validate_data(data)
      data.merge({
                   yunoo_name_fr: data[:yunoo_name_fr][0..24],
                   yunoo_name_en: data[:yunoo_name_en][0..19]
                 })
    end

    def fetch_data_from_openai
      # Define the futures
      yunoo_name_fr_future = if language_codes.include?(:fr)
                               Concurrent::Future.execute do
                                 OpenaiContentGenerationService.call(
                                   prompt: I18n.t('prompts.skills.yunoo_name', context:, locale: :fr),
                                   max_character: 25,
                                   language: :fr,
                                   truncate: false
                                 )
                               end
                             end

      # in english
      yunoo_name_en_future = if language_codes.include?(:en)
                               Concurrent::Future.execute do
                                 OpenaiContentGenerationService.call(
                                   prompt: I18n.t('prompts.skills.yunoo_name', context:, locale: :en),
                                   max_character: 40,
                                   language: :en,
                                   truncate: false
                                 )
                               end
                             end

      # Wait for all futures to complete and retrieve their values
      {
        yunoo_name_fr: yunoo_name_fr_future&.value!,
        yunoo_name_en: yunoo_name_en_future&.value!
      }
    end
  end
end
