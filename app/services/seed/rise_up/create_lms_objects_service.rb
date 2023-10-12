module Seed
  module RiseUp
    class CreateLmsObjectsService < ApplicationService
      #   def call
      #     create_training_path
      #   end

      #   private

      #   def fetch_user_on_riseup
      #   end

      #  def create_training_path
      #   user = fetch_user_on_riseup
      #   training = @account.lms_client.create_training(
      #     title: OpenaiContentGenerationService.call(
      #       prompt: I18n.t('prompts.riseup.training.title', locale: @account.default_language.code, context:, industry: ),
      #       language: @account.default_language.code
      #     ),
      #     type: 'partner',
      #     language: @account.default_language.code,
      #     description: OpenaiContentGenerationService.call(
      #       prompt: I18n.t('prompts.riseup.training.description', locale: @account.default_language.code, context:, industry: ),
      #       language: @account.default_language.code
      #     ),
      #     iduser: user.id,
      #     eduduration: 400
      #   )

      #   3.times do |i|
      #     @account.lms_client.create_training_module(
      #       title: OpenaiContentGenerationService.call(
      #         prompt: I18n.t('prompts.riseup.training_module.title', locale: @account.default_language.code, context:, industry: ),
      #         language: @account.default_language.code
      #       ),
      #       type: ['online', 'physical'].sample,
      #       description: OpenaiContentGenerationService.call(
      #         prompt: I18n.t('prompts.riseup.training_module.description', locale: @account.default_language.code, context:, industry: ),
      #         language: @account.default_language.code
      #       ),
      #       idtraining: training.id,
      #     )
      #   end
      #   # https://api.riseup.ai/apidoc/#api-Trainingpaths-PostTrainingpaths
      #   training_path = @account.lms_client.create_training_paths(
      #     iduser: user.id,
      #     title: OpenaiContentGenerationService.call(
      #       prompt: I18n.t('prompts.riseup.training_path.title', locale: @account.default_language.code, context:, industry: ),
      #       language: @account.default_language.code
      #     ),
      #     type: 'partner',
      #     description: OpenaiContentGenerationService.call(
      #       prompt: I18n.t('prompts.riseup.training_path.description', locale: @account.default_language.code, context:, industry: ),
      #       language: @account.default_language.code
      #     ),
      #   )
    end
  end
end
