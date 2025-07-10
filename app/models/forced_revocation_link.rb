# == Schema Information
#
# Table name: forced_revocation_links
#
#  id                        :bigint           not null, primary key
#  forced_revocation_date    :date
#  required_revocation_count :integer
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
#  index_forced_revocation_links_on_account_id       (account_id)
#  index_forced_revocation_links_on_organization_id  (organization_id)
#  index_forced_revocation_links_on_product_id       (product_id)
#  index_forced_revocation_links_on_subscription_id  (subscription_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
class ForcedRevocationLink < ApplicationRecord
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
           -> { where(access_histories: { rationale: 'willfull_revocation' }) },
           through: :access_histories,
           source: :registration

  has_many :forced_revoked_registrations,
           -> { where(access_histories: { rationale: 'forced_revocation' }) },
           through: :access_histories,
           source: :registration
  enum status: { unfullfilled: 'unfullfilled', fullfilled_by_manager: 'fullfilled_by_manager', auto_forced_fullfilled: 'auto_forced_fullfilled' },
       _prefix: true
  scope :forced_revocation_date_passed, -> { where('forced_revocation_date < ?', Date.today) }
  scope :overdue, -> { status_unfullfilled.forced_revocation_date_passed }

  def forced_revocation_due?
    # rename expiration_date to forced_revocation_date
    forced_revocation_date >= Date.today
  end

  def forced_revocation_deadline
    forced_revocation_date + account.global_config.subscription_grace_period_in_days
  end

  def start_notifications_date
    forced_revocation_date - account.global_config.revocation_notice_period_in_days.days
  end
end
