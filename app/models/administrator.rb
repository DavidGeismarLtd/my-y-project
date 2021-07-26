# frozen_string_literal: true

# administrator class
class Administrator < User
  MAX_PER_ACCOUNT = 3
  MAX_PER_ACCOUNT_TEST = 10
  # account owner account has administrator account on it
  has_one :ownable_account, class_name: 'Account', foreign_key: :account_owner_id, inverse_of: 'account_owner'
  # admin has account_id on it
  validate :max_num_admins
  validate :single_email_recipient_per_account
  validate :only_email_and_max_num_admins, on: [:create_via_admin_dashboard]

  def max_num_admins
    return if Administrator.count < max_admins_per_account

    errors.add(
      :max_num_admins,
      I18n.t(
        'activerecord.errors.models.administrator.max_reached'
      )
    )
  end

  def single_email_recipient_per_account
    return unless account.email_recipient

    errors.add(
      :max_email_recipients,
      I18n.t(
        'activerecord.errors.models.administrator.already_email_recipient'
      )
    )
  end

  private

  def max_admins_per_account
    return MAX_PER_ACCOUNT_TEST if ApplicationController.helpers.lms_test_account?

    MAX_PER_ACCOUNT
  end

  def only_email_and_max_num_admins
    # removes all errors except the given keys.
    # so if you want to check email and max_num_admins
    errors.slice!(
      :email,
      :max_num_admins
    )
  end
end
