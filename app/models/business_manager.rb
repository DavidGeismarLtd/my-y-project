# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
#  company                      :string
#  confirmation_sent_at         :datetime
#  confirmation_token           :string
#  confirmed_at                 :datetime
#  email                        :string           default(""), not null
#  email_recipient              :boolean          default(FALSE)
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
#  lms_email                    :string
#  phone                        :string
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  role                         :string
#  type                         :string           default("Customer")
#  uid                          :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint
#  business_manager_id          :bigint
#  invited_by_id                :bigint
#  learning_360_id              :string
#  stripe_id                    :string
#
# Indexes
#
#  index_users_on_account_id                         (account_id)
#  index_users_on_business_manager_id                (business_manager_id)
#  index_users_on_confirmation_token                 (confirmation_token) UNIQUE
#  index_users_on_email_and_account_id               (email,account_id) UNIQUE
#  index_users_on_invitation_token                   (invitation_token) UNIQUE
#  index_users_on_invited_by_id                      (invited_by_id)
#  index_users_on_invited_by_type_and_invited_by_id  (invited_by_type,invited_by_id)
#  index_users_on_reset_password_token               (reset_password_token) UNIQUE
#
class BusinessManager < User
  # after_create :skip_confirmation!, if: -> { !account.global_config&.send_customer_confirmation_email }
  # include Lms::User
  # has_many :tickets, dependent: :nullify, foreign_key: 'user_id'
  has_many :payment_transactions, dependent: :nullify, foreign_key: 'user_id'
  has_many :invoices, dependent: :destroy, foreign_key: 'user_id'
  has_many :business_managers_learning_item_credits, foreign_key: 'user_id'
  has_many :collaborators
  has_many :collaborator_registrations, class_name: 'Registration'


  def valid_credits
    business_managers_learning_item_credits
      .where(status: 'valid')
  end

  def collaborator_registrations_for(learning_item)
      collaborator_registrations.where(
        learning_item: learning_item
      )
  end
  # has_many :programs, through: :registrations
  # has_many :groups, through: :registrations

  # def registration_for_product(product)
  #   registrations.where(
  #     product_id: product.id
  #   ).first
  # end

  # def lms_email_alias
  #   alias_key = "##{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
  #   email_parts = email.split('@')
  #   "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  # end
end
