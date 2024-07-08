# frozen_string_literal: true

# == Schema Information
#
# Table name: billing_details
#
#  id                          :bigint           not null, primary key
#  billable_kind               :string           default("individual")
#  city                        :string
#  company_name                :string
#  company_number              :string
#  contact_email               :string
#  contact_first_name          :string
#  contact_last_name           :string
#  contact_phone               :string
#  country                     :string
#  current_increment           :integer          default(0)
#  email                       :string
#  first_name                  :string
#  invoice_prefix              :string
#  last_name                   :string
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
#  organization_id             :bigint
#  user_id                     :bigint
#
# Indexes
#
#  index_billing_details_on_account_id       (account_id)
#  index_billing_details_on_organization_id  (organization_id)
#  index_billing_details_on_user_id          (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (user_id => users.id)
#
class BillingDetail < ApplicationRecord
  include Tenantable
  belongs_to :organization, optional: true
  belongs_to :user, optional: true
  # validations
  validates :line_1, :city, :country, :email, :postal_code,
            presence: true, on: :update
  validates :current_increment, numericality: { greater_than_or_equal_to: 0 }, on: :update

  def entity_name
    if company_name.present?
      company_name
    else
      "#{user.first_name} #{user.last_name}"
    end
  end
end
