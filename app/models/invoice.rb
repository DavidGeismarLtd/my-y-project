# == Schema Information
#
# Table name: invoices
#
#  id                     :bigint           not null, primary key
#  amount_discount_cents  :integer
#  amount_subtotal_cents  :integer
#  amount_tax_cents       :integer
#  amount_total_cents     :integer
#  currency               :string
#  from_city              :string
#  from_company_name      :string
#  from_company_number    :string
#  from_country           :string
#  from_email             :string
#  from_line_1            :string
#  from_line_2            :string
#  from_postal_code       :string
#  from_tax_number        :string
#  number                 :string
#  status                 :string
#  to_city                :string
#  to_country             :string
#  to_email               :string
#  to_full_name           :string
#  to_line_1              :string
#  to_line_2              :string
#  to_phone               :string
#  to_postal_code         :string
#  to_tax_number          :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  account_id             :bigint           not null
#  payment_transaction_id :bigint           not null
#  user_id                :bigint           not null
#
# Indexes
#
#  index_invoices_on_account_id              (account_id)
#  index_invoices_on_payment_transaction_id  (payment_transaction_id) UNIQUE
#  index_invoices_on_user_id                 (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (user_id => users.id)
#
class Invoice < ApplicationRecord
  has_one_attached :pdf_record, dependent: :detach
  has_many :invoice_items, dependent: :destroy
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :user
  belongs_to :payment_transaction
  monetize :amount_subtotal_cents, :amount_total_cents, :amount_tax_cents, :amount_discount_cents

  def to_address
    "#{to_line_1} #{to_line_2} #{to_postal_code} #{to_city}"
  end

  def to_line_1_2
    "#{to_line_1} #{to_line_2}"
  end

  def from_address
    "#{from_line_1} #{from_line_2} #{from_postal_code} #{from_city}"
  end
end
