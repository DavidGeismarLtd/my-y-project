# == Schema Information
#
# Table name: app_options_subscriptions
#
#  id            :bigint           not null, primary key
#  status        :string           default("active")
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  account_id    :bigint           not null
#  app_option_id :bigint           not null
#
# Indexes
#
#  index_app_options_subscriptions_on_account_id     (account_id)
#  index_app_options_subscriptions_on_app_option_id  (app_option_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (app_option_id => app_options.id)
#
class AppOptionsSubscription < ApplicationRecord
  belongs_to :app_option
  belongs_to :account
  scope :active, -> { where(status: 'active') }
end
