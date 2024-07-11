# frozen_string_literal: true

# == Schema Information
#
# Table name: billing_details
#
#  id                          :bigint           not null, primary key
#  billable_kind               :string           default("individual")
#  billable_type               :string
#  city                        :string
#  company_name                :string
#  company_number              :string
#  country                     :string
#  current_increment           :integer          default(0)
#  email                       :string
#  invoice_prefix              :string
#  line_1                      :string
#  line_2                      :string
#  name                        :string
#  phone                       :string
#  postal_code                 :string
#  send_invoice_after_checkout :boolean          default(FALSE), not null
#  tax_number                  :string
#  created_at                  :datetime         not null
#  updated_at                  :datetime         not null
#  account_id                  :bigint           not null
#  billable_id                 :bigint
#
# Indexes
#
#  index_billing_details_on_account_id  (account_id)
#  index_billing_details_on_billable    (billable_type,billable_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class BillingDetail < ApplicationRecord
  include Tenantable
  belongs_to :billable, polymorphic: true, optional: true
  # validations
  validates :line_1, :city, :country, :email, :postal_code,
            presence: true, on: :update
  validates :current_increment, numericality: { greater_than_or_equal_to: 0 }, on: :update
  validates :line_1, :city, :country, :postal_code, presence: true

  # Conditional validations
  with_options if: -> { billable_kind_individual? } do
    validates :first_name, :last_name, :email, :phone, presence: true
  end

  with_options if: -> { billable_kind_company? } do
    validates :company_name, :contact_email, :contact_first_name, :contact_last_name, :contact_phone, presence: true
  end

  enum billable_kind: { individual: 'individual', company: 'company' }, _prefix: true

  def entity_name
    if company_name.present?
      company_name
    else
      "#{user.first_name} #{user.last_name}"
    end
  end

  def contact_full_name
    "#{contact_first_name} #{contact_last_name}"
  end
end
