# == Schema Information
#
# Table name: forced_revokation_links
#
#  id                        :bigint           not null, primary key
#  forced_revokation_date    :date
#  required_revokation_count :integer
#  status                    :string           default("unfullfilled")
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  organization_id           :bigint           not null
#  product_id                :bigint           not null
#  subscription_id           :bigint           not null
#
# Indexes
#
#  index_forced_revokation_links_on_account_id       (account_id)
#  index_forced_revokation_links_on_organization_id  (organization_id)
#  index_forced_revokation_links_on_product_id       (product_id)
#  index_forced_revokation_links_on_subscription_id  (subscription_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
class ForcedRevokationLink < ApplicationRecord
  include Tenantable
  # the first two should probably be removed
  belongs_to :product
  belongs_to :organization
  # only keep subscription
  belongs_to :subscription
  has_many :access_histories, dependent: :nullify
  has_many :registrations, through: :access_histories
  # not the right way to do this
  has_many :willfully_revoked_registrations,
           -> { where(access_histories: { rationale: 'willfull_revokation' }) },
           through: :access_histories,
           source: :registration

  has_many :forced_revoked_registrations,
           -> { where(access_histories: { rationale: 'forced_revokation' }) },
           through: :access_histories,
           source: :registration
  enum :status,
       { unfullfilled: 'unfullfilled', fullfilled_by_manager: 'fullfilled_by_manager', auto_forced_fullfilled: 'auto_forced_fullfilled' }, _prefix: true
  scope :forced_revokation_date_passed, -> { where('expiration_date < ?', Date.today) }
  scope :overdue, -> { status_unfullfilled.forced_revokation_date_passed }

  def forced_revokation_due?
    # rename expiration_date to forced_revokation_date
    forced_revokation_date >= Date.today
  end
end
