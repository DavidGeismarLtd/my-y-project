# frozen_string_literal: true

# Author class
class BillingDetail < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  validates :company_name, :line_1_address, :city, :country, :email, :postal_code, :company_number, :tax_number, presence: true, on: :update

  def generate_next_invoice_number
    "#{invoice_prefix}#{current_increment + 1}"
  end
end
