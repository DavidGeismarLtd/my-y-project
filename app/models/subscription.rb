# == Schema Information
#
# Table name: subscriptions
#
#  id                   :bigint           not null, primary key
#  cancel_at            :datetime
#  canceled_at          :datetime
#  current_period_end   :datetime
#  current_period_start :datetime
#  start_date           :datetime
#  status               :string
#  stripe_data          :jsonb            not null
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  stripe_id            :string           not null
#  user_id              :bigint
#
# Indexes
#
#  index_subscriptions_on_account_id  (account_id)
#  index_subscriptions_on_stripe_id   (stripe_id) UNIQUE
#  index_subscriptions_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class Subscription < ApplicationRecord
  include Tenantable
  # associations
  has_many :stripe_events, dependent: :destroy
  has_many :registrations, dependent: :nullify
  has_many :access_histories, through: :registrations
  belongs_to :user
  # validations
  validates :stripe_id, presence: true, uniqueness: true
end
