class LmsUserCreationService < ApplicationService
  attr_accessor :user, :groups, :locale, :payment_transaction, :account

  def initialize(user:, locale:, groups: [], payment_transaction: nil)
    self.user = user
    self.account = user.account
    self.groups = groups
    self.locale = locale
    super()
  end

  def call
    if account.moodle_client
      # MoodleService
      moodle_user = account.moodle_client.users.create(
        username: user.full_name,
        # password: 'password',
        firstname: user.first_name,
        lastname: user.last_name,
        email: user.email
      )
      user.update(
        lms_data: moodle_user,
        lms_id: moodle_user['id'],
        lms_email: user.email,
        lms_creation_status: 'success'
      )
    else
      # threeSixtyLearning
      return user.add_to_groups_on_360(groups) if user.learning_360_id && groups.present?

      return if user.learning_360_id

      user.find_or_create_on_360(user_attributes)
      perform_custom_account_actions
    end
  end

  private

  def perform_custom_account_actions
    return unless CustomActions::OnLmsUserCreation.const_defined?(account.name.underscore.classify)

    CustomActions::OnLmsUserCreation.const_get(account.name.classify).call(user:, payment_transaction:)
  rescue StandardError => e
    Sentry.capture_exception(e)
  end

  def user_attributes
    {
      lang: locale,
      groups: ThreeSixtyLearning::Group.params_for_lms(groups)
    }
  end
end
