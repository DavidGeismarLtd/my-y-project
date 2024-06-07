# == Schema Information
#
# Table name: training_budget_transactions
#
#  id                     :bigint           not null, primary key
#  total_cents            :integer          default(0), not null
#  total_currency         :string           default("USD"), not null
#  account_id             :bigint           not null
#  organization_id        :bigint           not null
#  payment_transaction_id :bigint
#
# Indexes
#
#  index_training_budget_transactions_on_account_id              (account_id)
#  index_training_budget_transactions_on_organization_id         (organization_id)
#  index_training_budget_transactions_on_payment_transaction_id  (payment_transaction_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#
class TrainingBudgetTransaction < ApplicationRecord
  include Tenantable
  monetize :total_cents
  # associations
  belongs_to :organization
  belongs_to :payment_transaction, optional: true
  has_one :registration
end
