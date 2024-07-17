# == Schema Information
#
# Table name: quotes
#
#  id                                :bigint           not null, primary key
#  billable_kind                     :string           default("individual")
#  billable_type                     :string           not null
#  city                              :string
#  currency                          :string
#  expires_at                        :datetime
#  from_city                         :string
#  from_company_name                 :string
#  from_company_number               :string
#  from_country                      :string
#  from_email                        :string
#  from_line_1                       :string
#  from_line_2                       :string
#  from_postal_code                  :string
#  from_tax_number                   :string
#  number                            :string
#  phone_number                      :string
#  status                            :string           default("draft")
#  stripe_data                       :jsonb
#  subtotal_cents                    :integer
#  to_city                           :string
#  to_company_name                   :string
#  to_company_number                 :string
#  to_contact_email                  :string
#  to_contact_first_name             :string
#  to_contact_last_name              :string
#  to_contact_phone                  :string
#  to_country                        :string
#  to_email                          :string
#  to_first_name                     :string
#  to_last_name                      :string
#  to_line_1                         :string
#  to_line_2                         :string
#  to_phone                          :string           not null
#  to_postal_code                    :string
#  to_tax_number                     :string
#  total_cents                       :integer
#  total_discount_cents              :integer
#  total_tax_cents                   :integer
#  total_with_tax_and_discount_cents :integer          default(0), not null
#  total_with_tax_cents              :integer
#  total_without_tax_cents           :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  account_id                        :bigint           not null
#  billable_id                       :bigint           not null
#  stripe_quote_id                   :string
#  user_id                           :bigint           not null
#
# Indexes
#
#  index_quotes_on_account_id  (account_id)
#  index_quotes_on_billable    (billable_type,billable_id)
#  index_quotes_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class Quote < ApplicationRecord
  include Tenantable
  include LineItemableSupport
  include BillableItemSupport
  # validates :first_name, presence: true
  # validates :last_name, presence: true
  # validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true
  # validates :company_name, presence: true
  # belongs_to :user
  # belongs_to :organization, optional: true
  has_one :invoice, dependent: :destroy, as: :originator
  enum status: { draft: 'draft', open: 'open', accepted: 'accepted', canceled: 'canceled' }, _prefix: true

  # attach pdf
  has_one_attached :pdf

  present_select_options(:status)

  def customer_full_name
    "#{first_name} #{last_name}"
  end
end
