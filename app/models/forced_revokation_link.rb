# == Schema Information
#
# Table name: forced_revokation_links
#
#  id                        :bigint           not null, primary key
#  expiration_date           :date
#  required_revokation_count :integer
#  status                    :string
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  organization_id           :bigint           not null
#  product_id                :bigint           not null
#
# Indexes
#
#  index_forced_revokation_links_on_account_id       (account_id)
#  index_forced_revokation_links_on_organization_id  (organization_id)
#  index_forced_revokation_links_on_product_id       (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (product_id => products.id)
#
class ForcedRevokationLink < ApplicationRecord
  include Tenantable
  # the first two should probably be removed
  belongs_to :product
  belongs_to :organization
  # only keep subscription
  belongs_to :subscription
  enum :status,
       { unfullfilled: 'unfullfilled', fullfilled_by_manager: 'fullfilled_by_manager', forced_fullfilled: 'forced_fullfilled' }, _prefix: true
  scope :forced_revokation_date_passed, -> { where('expiration_date < ?', Date.today) }
  scope :overdue, -> { status_unfullfilled.forced_revokation_date_passed }
    .where.not(required_revokation_count: 0)
  def forced_revokation_due?
    # rename expiration_date to forced_revokation_date
    forced_revokation_date >= Date.today
  end
end
