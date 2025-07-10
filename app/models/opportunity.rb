# == Schema Information
#
# Table name: opportunities
#
#  id         :bigint           not null, primary key
#  data       :jsonb
#  status     :string           default("pending"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_opportunities_on_account_id  (account_id)
#  index_opportunities_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class Opportunity < ApplicationRecord
  include Tenantable
  include LineItemableSupport
  belongs_to :user

  enum status: {
    pending: 'pending',
    accepted: 'accepted',
    canceled: 'canceled'
  }, _prefix: true

  present_select_options(:status)
end
