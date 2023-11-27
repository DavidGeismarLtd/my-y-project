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
    config.each do |field_config|
      value = data[field_config['name']]
      if field_config['required'] && value.blank?
        errors.add(:data, "#{field_config['name']} is required")
      end
      # Additional validation logic based on type, etc.
    end
  end
end
