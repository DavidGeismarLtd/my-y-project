# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
class LmsGroupsRegistrationService
  def initialize(user_id:, group_ids:, payment_transaction_id:, user_locale:)
    @user = User.find(user_id)
    @payment_transaction = PaymentTransaction.find(payment_transaction_id)
    @subscription_model = SubscriptionModel.find(subscription_model_ids)
    @user_locale = user_locale
  end

  def perform
    find_or_create_user_on_360
    if @subscription_model.time_period
      @user.account.lms_client.update_user(
        @user.learning_360_id,
        toDeactivateAt: deactivation_date
      )
    end
    Subscription.create!(
      user: @user,
      subscription_model: @subscription_model,
      deactivates_on: deactivation_date.to_date
    )
  end

  private

  def find_or_create_user_on_360
    if @user.learning_360_id
      @user.add_to_groups_on_360(@subscription_model.groups)
    else
      @user.find_or_create_on_360(@user_locale, @subscription_model.groups)
    end
  end

  def deactivation_date
    @deactivation_date ||= (Date.today + @subscription_model.time_period).strftime('%Y-%m-%d')
  end
end
