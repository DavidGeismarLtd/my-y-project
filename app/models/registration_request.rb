# == Schema Information
#
# Table name: registration_requests
#
#  id              :bigint           not null, primary key
#  data            :jsonb            not null
#  status          :string           default("pending"), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  organization_id :bigint
#  user_id         :bigint           not null
#
# Indexes
#
#  index_registration_requests_on_account_id       (account_id)
#  index_registration_requests_on_organization_id  (organization_id)
#  index_registration_requests_on_user_id          (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (user_id => users.id)
#
class RegistrationRequest < ApplicationRecord
  include Tenantable
  include LineItemableSupport
  belongs_to :organization, optional: true
  belongs_to :user

  validate :validate_data

  enum status: {
    pending: 'pending',
    approved: 'approved',
    rejected: 'rejected'
  }, _prefix: true

  present_select_options(:status)

  private

  def validate_data
    config = account.registration_request_data_config
    # Iterate over each field in all sections of all steps
    config['steps'].each do |step|
      step['sections'].each do |section|
        next unless section['fields'].present?

        section['fields'].each do |field_config|
          # Extract the field name and required status
          field_name = "data[#{field_config['name']}]"
          value = data.dig(field_config['name'])
          is_required = field_config['validations']&.dig(:presence)

          # Validate for presence if required
          errors.add(:data, "#{field_config['name']} is required") if is_required && value.blank?

          # Additional validation logic based on type, pattern, etc.
          if field_config['type'] == 'email' && value.present? && !valid_email?(value)
            errors.add(:data, "#{field_config['name']} is not a valid email")
          end

          # Add more validations as per your field types and validation rules
        end
      end
    end
  end

  def valid_email?(email)
    URI::MailTo::EMAIL_REGEXP.match?(email)
  end
end
