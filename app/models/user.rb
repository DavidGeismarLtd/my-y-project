# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
#  confirmation_sent_at         :datetime
#  confirmation_token           :string
#  confirmed_at                 :datetime
#  email                        :string           default(""), not null
#  encrypted_password           :string           default(""), not null
#  first_name                   :string
#  guest                        :boolean          default(FALSE)
#  invitation_accepted_at       :datetime
#  invitation_created_at        :datetime
#  invitation_limit             :integer
#  invitation_sent_at           :datetime
#  invitation_token             :string
#  invitations_count            :integer          default(0)
#  invited_by_type              :string
#  last_name                    :string
#  learning_360_creation_status :string
#  lms_data                     :jsonb            not null
#  lms_email                    :string
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  tax_number                   :string
#  title                        :string
#  type                         :string           default("Customer")
#  uid                          :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint
#  invited_by_id                :bigint
#  learning_360_id              :string
#  organization_id              :bigint
#  stripe_live_id               :string
#  stripe_test_id               :string
#
# Indexes
#
#  index_users_on_account_id                         (account_id)
#  index_users_on_confirmation_token                 (confirmation_token) UNIQUE
#  index_users_on_email_and_account_id               (email,account_id) UNIQUE
#  index_users_on_invitation_token                   (invitation_token) UNIQUE
#  index_users_on_invited_by_id                      (invited_by_id)
#  index_users_on_invited_by_type_and_invited_by_id  (invited_by_type,invited_by_id)
#  index_users_on_organization_id                    (organization_id)
#  index_users_on_reset_password_token               (reset_password_token) UNIQUE
#
class User < ApplicationRecord
  attr_accessor :skip_password_validation  # virtual attribute to skip password validation while saving

  has_one_attached :avatar, dependent: :detach
  acts_as_tenant(:account)
  devise(
    :invitable, :database_authenticatable, :registerable,
    :masqueradable,
    :recoverable, :validatable, :rememberable, :confirmable,
    request_keys: %i[subdomain domain]
  )
  has_many :organizations_users
  has_many :registrations, dependent: :destroy
  has_many :import_jobs, dependent: :destroy
  scope :without_registrations, -> { where.missing(:registrations) }
  scope :with_registration_to_learning_item, lambda { |learning_item|
    joins(:registrations)
      .where(
        'registrations.learning_item_id': learning_item.id,
        'registrations.learning_item_type': learning_item.class.to_s
      )
  }
  scope :without_registration_to_learning_item, lambda { |learning_item|
    where.not(
      'registrations.learning_item_id': learning_item.id,
      'registrations.learning_item_type': learning_item.class.to_s
    )
  }
  has_many :tickets, dependent: :destroy
  devise :omniauthable, omniauth_providers: %i[facebook google_oauth2]
  belongs_to :account

  def full_name
    "#{first_name} #{last_name}"
  end

  def registrations_for_organization(organization)
    registrations.where(
      organization_id: organization.id
    )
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
      if data = session['devise.google_oauth2'] && session['devise.google_oauth2_data']['extra']['raw_info'] && user.email.blank?
        user.email = data['email']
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

  def organization_manager?
    organization_owner? || type == 'OrganizationManager'
  end

  def account_owner?
    type == 'AccountOwner'
  end

  def manager?
    type == 'Manager'
  end

  def organization_owner?
    type == 'OrganizationOwner'
  end

  def password_required?
    return false if skip_password_validation

    super
  end
end
