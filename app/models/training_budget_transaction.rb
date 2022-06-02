class TrainingBudgetTransaction < ApplicationRecord
  monetize :total_cents
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :organization
  belongs_to :payment_transaction
end
