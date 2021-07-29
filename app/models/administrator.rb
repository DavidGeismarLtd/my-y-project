# frozen_string_literal: true

# administrator class
class Administrator < ApplicationRecord
  MAX_PER_ACCOUNT = 3
  MAX_PER_ACCOUNT_TEST = 10
  acts_as_tenant(:account)
  # account owner account has administrator account on it
  has_one :ownable_account, class_name: 'Account', foreign_key: :account_owner_id, inverse_of: 'account_owner'
  # admin has account_id on it
  belongs_to :account
  devise :invitable, :database_authenticatable,
         :recoverable, :rememberable, :validatable, request_keys: %i[subdomain domain]
  # This adds another email-validation on top of devise email validation
  # resulting in 2 error messages
  # check if there's way to scope email validation on account without having this extra one
  validates :email, presence: true, format: { with: Devise.email_regexp }, uniqueness: { scope: :account_id }
  validate :max_num_admins, on: :create
  validate :single_email_recipient_per_account
  validate :only_email_and_max_num_admins, on: [:create_via_admin_dashboard]
  with_options(on: %i[import draft published upcoming]) do |at_import|
    at_import.validates :title, :author, presence: true
  end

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

    if email_recipient && id != account.email_recipient.id
      errors.add(
        :max_email_recipients,
        I18n.t(
          'activerecord.errors.models.administrator.already_email_recipient'
        )
      )
    end # check because user might just be trying to change email_recipient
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

  def self.find_for_authentication(warden_conditions)
    account = Account.find_by(
      subdomain: warden_conditions[:subdomain],
      domain: warden_conditions[:domain]
    )
    where(email: warden_conditions[:email], account_id: account.id).first
  end
end
