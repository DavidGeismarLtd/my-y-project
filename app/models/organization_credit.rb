# == Schema Information
#
# Table name: organization_credits
#
#  id                     :bigint           not null, primary key
#  granted_at             :datetime
#  status                 :string           default("valid")
#  used_at                :datetime
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  account_id             :bigint
#  organization_id        :bigint
#  payment_transaction_id :bigint
#  product_id             :bigint
#  user_id                :bigint
#
# Indexes
#
#  index_organization_credits_on_account_id              (account_id)
#  index_organization_credits_on_organization_id         (organization_id)
#  index_organization_credits_on_payment_transaction_id  (payment_transaction_id)
#  index_organization_credits_on_product_id              (product_id)
#  index_organization_credits_on_user_id                 (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#
class OrganizationCredit < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :organization
  belongs_to :product
  belongs_to :payment_transaction, optional: true
  enum status: { valid: 'valid', used: 'used' },
       _prefix: :session_subscription_mode

  def self.present_statuses_select
    OrganizationCredit.statuses.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.organization_credit.statuses.#{k}"
      end
    end
  end
end
