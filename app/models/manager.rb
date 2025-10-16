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
class Manager < User
  # validations
  validate :validate_access_control_list

  def has_acl_for(requested_resource, action)
    acl = if access_control_list.is_a?(Hash)
            access_control_list
          else
            JSON.parse(access_control_list)
          end
    acl
      .with_indifferent_access
      .fetch(requested_resource, nil)
      .fetch(action.to_s, nil)
  end

  private

  def validate_access_control_list
    hash_access_control_list = if access_control_list.is_a?(Hash)
                                 access_control_list
                               else
                                 JSON.parse(access_control_list)
                               end
    unless hash_access_control_list.is_a?(Hash)
      errors.add(:access_control_list, 'must be a hash')
      return
    end

    ::AccessControlListTemplates.account_owner_level.each do |key, value_hash|
      unless hash_access_control_list.key?(key.to_s)
        errors.add(:access_control_list, "must have key '#{key}'")
        return
      end
      value_hash.each do |inner_key, _|
        unless hash_access_control_list[key.to_s].key?(inner_key.to_s)
          errors.add(:access_control_list, "must have key '#{inner_key}' under '#{key}'")
          next
        end

        unless [true, false].include?(hash_access_control_list[key.to_s][inner_key.to_s])
          errors.add(:access_control_list, "value for '#{inner_key}' under '#{key}' must be true or false")
        end
      end
      hash_access_control_list.each do |key, value_hash|
        unless ::AccessControlListTemplates.account_owner_level.with_indifferent_access.key?(key.to_sym)
          errors.add(:access_control_policy, "has extra key '#{key}'")
          return
        end
        # Check for extra keys within each model's hash
        value_hash.each do |inner_key, _|
          unless ::AccessControlListTemplates.account_owner_level.with_indifferent_access[key.to_sym].key?(inner_key.to_sym)
            errors.add(:access_control_policy, "has extra key '#{inner_key}' under '#{key}'")
            return
          end
        end
      end
    end
  end
end
