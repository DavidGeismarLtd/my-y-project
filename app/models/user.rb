# frozen_string_literal: true

class User < ApplicationRecord
  acts_as_tenant(:account)
  devise(
    :invitable, :database_authenticatable, :registerable,
    :masqueradable,
    :recoverable, :validatable, :rememberable, :confirmable,
    request_keys: %i[subdomain domain]
  )
  devise :omniauthable, omniauth_providers: %i[facebook google_oauth2]
  belongs_to :account

  def full_name
    "#{first_name} #{last_name}"
  end

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.lms_email = auth.info.email
      user.type = 'Customer'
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

  def super_admin?
    admin? && account.name == Account::MAIN_APP_NAME
  end

  def admin?
    manager? || account_owner?
  end

  def customer?
    type == 'Customer'
  end

  def account_owner?
    type == 'AccountOwner'
  end

  def manager?
    type == 'Manager'
  end

  def admin?
    %w[Manager AccountOwner].include?(type)
  end
end
