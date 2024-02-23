# == Schema Information
#
# Table name: application_fee_refunds
#
#  id                     :bigint           not null, primary key
#  stripe_data            :jsonb            not null
#  created_at             :datetime
#  updated_at             :datetime
#  payment_transaction_id :bigint           not null
#
# Indexes
#
#  index_application_fee_refunds_on_payment_transaction_id  (payment_transaction_id)
#
# Foreign Keys
#
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#
class ApplicationFeeRefund < ApplicationRecord
  belongs_to :payment_transaction
end
