# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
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
#  lms_data                     :jsonb            not null
#  lms_email                    :string
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  type                         :string           default("Customer")
#  uid                          :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint
#  invited_by_id                :bigint
#  learning_360_id              :string
#  organization_id              :bigint
#  stripe_id                    :string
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
class Collaborator < User
  after_create :skip_confirmation!
  include Lms::User
  belongs_to :organization
  has_many :registrations, foreign_key: :user_id
  has_many :programs, through: :registrations
  has_many :groups, through: :registrations

  def registration_for_product(product)
    registrations.where(
      product_id: product.id
    ).first
  end

  def lms_email_alias
    alias_key = "##{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
    email_parts = email.split('@')
    "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  end

  def valid_custom_fields
    potential_custom_fields = lms_data.except('title', 'role', 'group_id', 'organization', 'password', 'language',
                                              'automatic_deletion', 'additional_information', 'label')

    potential_custom_fields.map do |key, value|
      custom_field = CustomField.where("lms_data::jsonb -> 'name' = ?", key).first
      return { custom_field._id => value } if custom_field
    end
    # @valid_custom_fields ||= # search in custom fields to see if it exists
    # poten
  end

  def save_with_lms!
    ActiveRecord::Base.transaction do
      save!
      save_on_lms!
      if lms_data['automatic_deletion']
        binding.pry
        account.lms_client.update_user(
          toDeactivateAt: Date.new(lms_data['automatic_deletion']).strftime('%Y-%m-%d')
        )
      end

      if valid_custom_fields.present?
        valid_custom_fields.each do |custom_field_id, custom_field_value|
          binding.pry
          account.lms_client.add_custom_field_value(
            collection: 'users',
            target_id: _id,
            value: custom_field_value,
            custom_field_id: custom_field_id
          )
        end
      end
    end
  end
end
