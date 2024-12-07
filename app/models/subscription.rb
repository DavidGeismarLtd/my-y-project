# == Schema Information
#
# Table name: subscriptions
#
#  id                     :bigint           not null, primary key
#  cancel_at              :datetime
#  canceled_at            :datetime
#  current_period_end     :datetime
#  current_period_start   :datetime
#  start_date             :datetime
#  status                 :string
#  stripe_data            :jsonb            not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  account_id             :bigint           not null
#  payment_transaction_id :bigint           not null
#  quote_id               :bigint
#  stripe_id              :string           not null
#  user_id                :bigint           not null
#
# Indexes
#
#  index_subscriptions_on_account_id              (account_id)
#  index_subscriptions_on_payment_transaction_id  (payment_transaction_id)
#  index_subscriptions_on_quote_id                (quote_id)
#  index_subscriptions_on_stripe_id               (stripe_id) UNIQUE
#  index_subscriptions_on_user_id                 (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (quote_id => quotes.id)
#  fk_rails_...  (user_id => users.id)
#
class Subscription < ApplicationRecord
  include Tenantable
  # associations
  has_many :stripe_events, dependent: :destroy
  has_many :registrations, dependent: :nullify
  has_many :access_histories, through: :registrations
  has_many :organization_credits, dependent: :destroy
  has_many :invoices, dependent: :destroy, as: :originator
  has_one :forced_revocation_link, dependent: :destroy
  belongs_to :payment_transaction, optional: true
  belongs_to :user
  belongs_to :quote, optional: true
  # validations
  validates :stripe_id, presence: true, uniqueness: true
end
