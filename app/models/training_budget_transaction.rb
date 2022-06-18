# == Schema Information
#
# Table name: training_budget_transactions
#
#  id                     :bigint           not null, primary key
#  total_cents            :integer          default(0), not null
#  total_currency         :string           default("EUR"), not null
#  account_id             :bigint
#  organization_id        :bigint
#  payment_transaction_id :bigint
#
# Indexes
#
#  index_training_budget_transactions_on_account_id              (account_id)
#  index_training_budget_transactions_on_organization_id         (organization_id)
#  index_training_budget_transactions_on_payment_transaction_id  (payment_transaction_id)
#
class TrainingBudgetTransaction < ApplicationRecord
  monetize :total_cents
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :organization
  belongs_to :payment_transaction, optional: true
  has_one :registration
end
