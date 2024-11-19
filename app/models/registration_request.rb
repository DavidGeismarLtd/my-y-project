# == Schema Information
#
# Table name: registration_requests
#
#  id              :bigint           not null, primary key
#  billable_kind   :string           default("individual")
#  billable_type   :string
#  data            :jsonb            not null
#  status          :string           default("pending"), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  billable_id     :integer
#  organization_id :bigint
#  user_id         :bigint           not null
#
# Indexes
#
#  index_registration_requests_on_account_id                     (account_id)
#  index_registration_requests_on_billable_id_and_billable_type  (billable_id,billable_type)
#  index_registration_requests_on_organization_id                (organization_id)
#  index_registration_requests_on_user_id                        (user_id)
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

  belongs_to :billable, polymorphic: true
  belongs_to :user

  enum billable_kind: { individual: 'individual', company: 'company' }, _prefix: true

  enum status: {
    pending: 'pending',
    approved: 'approved',
    rejected: 'rejected'
  }, _prefix: true

  present_select_options(:status, :billable_kinds)

  def valid_email?(email)
    URI::MailTo::EMAIL_REGEXP.match?(email)
  end
end
