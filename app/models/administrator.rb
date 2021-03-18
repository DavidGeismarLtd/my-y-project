# frozen_string_literal: true

class Administrator < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  validates :email, presence: true, format: { with: Devise.email_regexp }, uniqueness: { scope: :account_id }
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
end
