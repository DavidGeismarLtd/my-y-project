# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
#  access_control_list          :jsonb
#  email                        :string           default("")
#  encrypted_password           :string           default(""), not null
#  first_name                   :string
#  invitation_accepted_at       :datetime
#  invitation_created_at        :datetime
#  invitation_limit             :integer
#  invitation_sent_at           :datetime
#  invitation_token             :string
#  invitations_count            :integer          default(0)
#  invited_by_type              :string
#  last_name                    :string
#  lms_creation_status          :string
#  lms_data                     :jsonb            not null
#  lms_email                    :string
#  lms_suspension_date          :datetime
#  onboarding_tour_completed    :boolean          default(FALSE), not null
#  onboarding_tour_current_step :integer          default(0)
#  preferred_language           :string
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  stripe_data                  :jsonb
#  tax_number                   :string
#  title                        :string
#  type                         :string           default("Customer")
#  uid                          :string
#  username                     :string           not null
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#  invited_by_id                :bigint
#  lms_id                       :string
#  organization_id              :bigint
#  paystack_live_customer_id    :string
#  paystack_test_customer_id    :string
#  stripe_live_customer_id      :string
#  stripe_test_customer_id      :string
#
# Indexes
#
#  index_users_on_account_id                         (account_id)
#  index_users_on_invitation_token                   (invitation_token) UNIQUE
#  index_users_on_invited_by_id                      (invited_by_id)
#  index_users_on_invited_by_type_and_invited_by_id  (invited_by_type,invited_by_id)
#  index_users_on_lms_id_and_account_id              (lms_id,account_id) UNIQUE
#  index_users_on_organization_id                    (organization_id)
#  index_users_on_reset_password_token               (reset_password_token) UNIQUE
#  index_users_on_username_and_account_id            (username,account_id) UNIQUE
#  uniq_non_collab_email_per_account                 (lower((email)::text), account_id) UNIQUE WHERE (((type)::text <> 'Collaborator'::text) AND (email IS NOT NULL) AND ((email)::text <> ''::text))
#
class User < ApplicationRecord
  include Tenantable
  include CustomFieldSupport
  has_many :registration_requests, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :user_roles, dependent: :destroy
  has_many :roles, through: :user_roles

  before_validation :set_username_from_email, if: -> { new_record? && username.blank? && email.present? && provider.blank? }
  # devise
  devise(
    :invitable, :database_authenticatable, :registerable,
    :masqueradable,
    :recoverable, :validatable, :rememberable,
    request_keys: %i[subdomain domain]
  )
  # omniauth
  devise :omniauthable, omniauth_providers: %i[facebook google_oauth2]
  # specific accessor
  attr_accessor :skip_password_validation # virtual attribute to skip password validation while saving

  # associations
  has_one_attached :avatar, dependent: :detach
  has_many :organizations_users
  has_many :organizations, through: :organizations_users
  has_many :registrations, dependent: :destroy
  has_many :yunoo_paths, through: :registrations, source: :learning_item, source_type: 'Yunoo::Path',
                         class_name: 'Yunoo::Path'
  has_many :three_sixty_learning_path_sessions, through: :registrations, source: :learning_item, source_type: 'ThreeSixtyLearning::PathSession',
                                                class_name: 'ThreeSixtyLearning::PathSession'
  has_many :three_sixty_learning_sessions, through: :registrations, source: :learning_item, source_type: 'ThreeSixtyLearning::Session',
                                           class_name: 'ThreeSixtyLearning::Session'
  has_many :three_sixty_learning_groups, through: :registrations, source: :learning_item, source_type: 'ThreeSixtyLearning::Group',
                                         class_name: 'ThreeSixtyLearning::Group'
  has_many :rise_up_trainings, through: :registrations, source: :learning_item, source_type: 'RiseUp::Training',
                               class_name: 'RiseUp::Training'
  has_many :rise_up_training_paths, through: :registrations, source: :learning_item, source_type: 'RiseUp::TrainingPath',
                                    class_name: 'RiseUp::TrainingPath'

  has_many :import_jobs, dependent: :destroy
  has_many :tickets, dependent: :destroy
  has_many :quotes, dependent: :destroy
  has_many :opportunities, dependent: :destroy

  validates :invitation_token, uniqueness: true, allow_nil: true
  validates :lms_id, uniqueness: { scope: :account_id }, allow_nil: true
  validates :reset_password_token, uniqueness: true, allow_nil: true
  validates :username, presence: true, uniqueness: { scope: :account_id }

  # scopes
  scope :with_registration_to_learning_item, lambda { |learning_item|
    joins(:registrations)
      .where(
        'registrations.learning_item_id': learning_item.id,
        'registrations.learning_item_type': learning_item.class.to_s
      )
  }

  scope :with_revoked_registration_to_learning_item, lambda { |learning_item|
    joins(:registrations)
      .where(
        'registrations.learning_item_id': learning_item.id,
        'registrations.learning_item_type': learning_item.class.to_s,
        'registrations.access_status': 'revoked'
      )
  }

  scope :with_granted_registration_to_learning_item, lambda { |learning_item|
    joins(:registrations)
      .where(
        'registrations.learning_item_id': learning_item.id,
        'registrations.learning_item_type': learning_item.class.to_s,
        'registrations.access_status': 'granted'
      )
  }

  def owns_organization_with_budget_mode?
    respond_to?(:organization) && organization.management_mode_budget?
  end

  def is_customer_or_owns_organization_with_buy_mode?
    is_a?(Customer) || owns_organization_with_buy_mode?
  end

  def owns_organization_with_buy_mode?
    respond_to?(:organization) && organization.management_mode_buy?
  end

  def learning_items
    case account.lms_type
    when 'yunoo'
      yunoo_paths
    when 'three_sixty_learning'
      three_sixty_learning_path_sessions + three_sixty_learning_sessions + three_sixty_learning_groups
    end
  end

  def initials
    if first_name && last_name
      "#{first_name[0]}#{last_name[0]}".upcase
    elsif email
      email[0..1].upcase
    end
  end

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
      if data = session['devise.google_oauth2'] && session['devise.google_oauth2_data']['extra']['raw_info'] && user.email.blank?
        user.email = data['email']
      end
    end
  end

  def has_access_to_learning_item?(learning_item)
    Registration.find_by(
      user: self,
      learning_item:,
      access_status: 'granted'
    )
  end

  def has_access_to_product?(product)
    customer? && registration_granted_for_product(product)
  end

  def self.find_for_authentication(warden_conditions)
    account = Account.find_by(
      subdomain: warden_conditions[:subdomain],
      domain: warden_conditions[:domain]
    )
    where(email: warden_conditions[:email], account_id: account.id).first
  end

  # The user will use this username to log in to the Moodle instance.
  # It needs to be unique. This may be changed.
  # A user's name can only contain alphabetical letters in lowercase, numbers, hyphen '-', underscore '_', period '.',
  # or an at character '@' - unless you enable '
  # Allow extended characters in usernames' ( Site Administration > Security > Site Policies)
  def moodle_username
    # Transliterate to remove accents
    transliterated_name = I18n.transliterate(full_name)

    # Remove special characters and convert to lowercase
    sanitized_name = transliterated_name.downcase.gsub(/[^a-z0-9\s]/i, '').gsub(' ', '')

    # Generate username and limit to 15 characters
    "#{id}#{sanitized_name}"[0..14]
  end

  # Helper method to check if a user has a specific role
  def has_role?(role_name)
    roles.any? { |role| role.name == role_name }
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

  def collaborator?
    type == 'Collaborator'
  end

  def organization_owner?
    type == 'OrganizationOwner'
  end

  def password_required?
    return false if skip_password_validation

    super
  end

  # This override makes email optional for users that have a provider set (i.e. JWT users)
  def email_required?
    provider.blank?
  end

  def email_changed?
    email_required? && super
  end


  def set_username_from_email
    self.username = email
  end
end
