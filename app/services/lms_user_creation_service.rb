class LmsUserCreationService < ApplicationService
  attr_accessor :user, :groups, :locale
  def initialize(user:, locale:, groups: [])
    self.user = user
    self.groups = groups
    self.locale = locale
  end

  def call
    return user.add_to_groups_on_360(@groups) if user.learning_360_id && groups.present?

    user.find_or_create_on_360(locale, groups)
    @user.find_or_create_on_360(user_attributes)
  end

  private

  def user_attributes
    {
      lang: locale,
      groups: Group.params_for_lms(groups)
    }
  end
end
