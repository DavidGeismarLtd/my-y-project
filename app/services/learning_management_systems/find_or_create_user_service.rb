module LearningManagementSystems
  class FindOrCreateUserService < ApplicationService
    attr_accessor :account, :locale, :groups, :user, :user_activation_date

    def initialize(user:, groups: [], locale: 'fr', user_activation_date: nil)
      self.account = user.account
      self.user = user
      self.locale = locale
      self.groups = groups
      self.user_activation_date = user_activation_date
      super()
    end

    def call
      case account.lms_type
      when 'moodle'
        ::LearningManagementSystems::Moodle::FindOrCreateUserService.call(user:)
      when 'three_sixty_learning'
        ::LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService.call(
          user:,
          groups:,
          locale:
        )
      when 'rise_up'
        ::LearningManagementSystems::RiseUp::FindOrCreateUserService.call(
          user:,
          groups:,
          user_activation_date:,
        )
      when 'canvas_instructure'
        ::LearningManagementSystems::CanvasInstructure::FindOrCreateUserService.call(
          user:,
          locale:
        )
      end
    rescue *rescued_lms_api_errors => e
      send_user_creation_failure_email(e)
      Sentry.capture_exception(e)
      raise e
    end

    private

    def send_user_creation_failure_email(error)
      ::LearningManagementSystems::UserCreationFailureMailer.with(
        user:,
        failure_reason: error.message
      ).recap.deliver
    end

    def rescued_lms_api_errors
      [
        ::Learning360::ApiResponseError,
        ::MoodleRb::MoodleError,
        ::RiseUp::ApiResponseError
      ]
    end
  end
end
