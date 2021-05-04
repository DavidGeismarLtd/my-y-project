# frozen_string_literal: true

class Administrator < ApplicationRecord
  acts_as_tenant(:account)
  # account owner account has administrator account on it
  has_one :ownable_account, class_name: 'Account', foreign_key: :account_owner_id, inverse_of: 'account_owner'
  # admin has account_id on it
  belongs_to :account
  validates :email, presence: true, format: { with: Devise.email_regexp }, uniqueness: { scope: :account_id }
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :masqueradable
end
