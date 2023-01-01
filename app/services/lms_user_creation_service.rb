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
    return user.add_to_groups_on_360(groups) if user.learning_360_id && groups.present?

    return if user.learning_360_id

    user.find_or_create_on_360(user_attributes)

    return unless CustomActions::OnLmsUserCreation.const_defined?(account.name.classify)

    CustomActions::OnLmsUserCreation.const_get(account.name.classify).call(user:, payment_transaction:)
  end

  private

  def user_attributes
    {
      lang: locale,
      groups: Group.params_for_lms(groups)
    }
  end
end
