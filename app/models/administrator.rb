# frozen_string_literal: true

class Administrator < ApplicationRecord
  acts_as_tenant(:account)
  # account owner account has administrator account on it
  has_one :account, as: :proprietary_account
  # admin has account_id on it
  belongs_to :account
  validates :email, presence: true, format: { with: Devise.email_regexp }, uniqueness: { scope: :account_id }
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
end
