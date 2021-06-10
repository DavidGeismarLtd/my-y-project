# frozen_string_literal: true

class User < ApplicationRecord
  include Lms::User
  has_many :tickets, dependent: :nullify
  acts_as_tenant(:account)
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable
  validates :email, presence: true, format: { with: Devise.email_regexp }, uniqueness: { scope: :account_id }
  has_many :registrations, dependent: :destroy
  belongs_to :account

  def full_name
    "#{first_name} #{last_name}"
  end

  def lms_email_alias
    alias_key = "+#{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
    email_parts = email.split('@')
    "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  end
end
