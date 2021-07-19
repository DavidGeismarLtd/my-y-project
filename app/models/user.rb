# frozen_string_literal: true

class User < ApplicationRecord
  include Lms::User
  has_many :tickets, dependent: :nullify
  acts_as_tenant(:account)
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :validatable, :rememberable, :confirmable, request_keys: %i[subdomain domain]
  devise :omniauthable, omniauth_providers: %i[facebook google_oauth2]
  has_many :registrations, dependent: :destroy
  belongs_to :account

  def full_name
    "#{first_name} #{last_name}"
  end

  def lms_email_alias
    alias_key = "##{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
    email_parts = email.split('@')
    "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  end

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.first_name = auth.info.first_name
      user.last_name = auth.info.last_name
    end
  end

  def self.new_with_session(params, session)
    super.tap do |user|
      if data = session['devise.google_oauth2'] && session['devise.google_oauth2_data']['extra']['raw_info']
        user.email = data['email'] if user.email.blank?
      end
    end
  end

  def self.find_for_authentication(warden_conditions)
    account = Account.find_by(
      subdomain: warden_conditions[:subdomain],
      domain: warden_conditions[:domain]
    )
    where(email: warden_conditions[:email], account_id: account.id).first
  end
end
