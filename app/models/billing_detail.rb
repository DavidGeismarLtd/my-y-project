# frozen_string_literal: true

# == Schema Information
#
# Table name: billing_details
#
#  id                          :bigint           not null, primary key
#  city                        :string
#  company_name                :string
#  company_number              :string
#  country                     :string
#  current_increment           :integer          default(0)
#  email                       :string
#  invoice_prefix              :string
#  line_1_address              :string
#  line_2_address              :string
#  postal_code                 :string
#  send_invoice_after_checkout :boolean          default(FALSE)
#  tax_number                  :string
#  created_at                  :datetime         not null
#  updated_at                  :datetime         not null
#  account_id                  :bigint           not null
#
# Indexes
#
#  index_billing_details_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class BillingDetail < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  validates :company_name, :line_1_address, :city, :country, :email, :postal_code, :company_number, :tax_number,
            presence: true, on: :update
  validates :current_increment, numericality: { greater_than_or_equal_to: 0 }, on: :update

  def generate_next_invoice_number
    "#{invoice_prefix}#{current_increment + 1}"
  end
end
