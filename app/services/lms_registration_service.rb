# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
class LmsRegistrationService
  def initialize(user_id:, session_ids:, payment_transaction_id:, user_locale:)
    @user = User.find(user_id)
    @payment_transaction = PaymentTransaction.find(payment_transaction_id)
    @sessions = Session.find(session_ids.split(','))
    @groups = find_all_group_automations
    @user_locale = user_locale
  end

  def perform
    # if user is not first_time buyer
    if @user.learning_360_id
      @user.add_to_groups_on_360(@groups)
    else
      @user.find_or_create_on_360(@user_locale, @groups)
    end
    create_registrations
  end

  private

  def find_all_group_automations
    groups = []
    @sessions.each do |session|
      groups << session.all_group_automations
    end
    groups.flatten.uniq
  end

  def create_registrations
    @sessions.each do |session|
      Registration.create_with_360(
        account: @user.account,
        user: @user,
        session: session,
        payment_transaction: @payment_transaction
      )
    end
  end
end
