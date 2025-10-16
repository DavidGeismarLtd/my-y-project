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
class Collaborator < User
  attr_accessor :skip_password_validation

  has_many :organizations, through: :organizations_users, foreign_key: 'user_id'
  has_many :registrations, dependent: :destroy, foreign_key: :user_id
  has_many :programs, through: :registrations
  has_many :groups, through: :registrations

  def registration_for_product(product)
    registrations.where(
      product_id: product.id
    ).first
  end

  def registered_for_learning_item?(learning_item)
    registrations.where(
      learning_item:
    ).present?
  end

  def lms_email_alias
    alias_key = "##{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
    email_parts = email.split('@')
    "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  end

  def save_with_lms!
    ActiveRecord::Base.transaction do
      save!
      save_on_lms!
      if lms_data['automatic_deletion']
        account.lms_client.update_user(
          toDeactivateAt: Date.new(lms_data['automatic_deletion']).strftime('%Y-%m-%d')
        )
      end

      if valid_custom_fields.present?
        valid_custom_fields.each do |custom_field_id, custom_field_value|
          collaborator.account.lms_client.add_custom_field_value(
            collection: 'users',
            target_id: collaborator._id,
            value: custom_field_value,
            custom_field_id:
          )
        end
      end
    end
  end

  protected

  # This override makes email optional for users that have a provider set (i.e. JWT users)
  def email_required?
    !username.present?
  end

  def password_required?
    return false if skip_password_validation

    super
  end
end
