# == Schema Information
#
# Table name: quotes
#
#  id                   :bigint           not null, primary key
#  billable_type        :string           not null
#  city                 :string
#  company_name         :string
#  country              :string
#  currency             :string
#  email                :string
#  expires_at           :datetime
#  first_name           :string
#  last_name            :string
#  line_1               :string
#  line_2               :string
#  number               :string
#  phone                :string           not null
#  phone_number         :string
#  postal_code          :string
#  status               :string           default("draft")
#  stripe_data          :jsonb
#  subtotal_cents       :integer
#  tax_number           :string
#  total_cents          :integer
#  total_discount_cents :integer
#  total_tax_cents      :integer
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  billable_id          :bigint           not null
#  stripe_quote_id      :string
#  user_id              :bigint           not null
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
  # validates :first_name, presence: true
  # validates :last_name, presence: true
  # validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true
  # validates :company_name, presence: true
  # belongs_to :user
  # belongs_to :organization, optional: true
  belongs_to :billable, polymorphic: true
  belongs_to :user
  has_one :invoice, dependent: :destroy, as: :originator
  enum status: { draft: 'draft', open: 'open', accepted: 'accepted', canceled: 'canceled' }, _prefix: true

  # attach pdf
  has_one_attached :pdf

  present_select_options(:status)

  def customer_full_name
    "#{first_name} #{last_name}"
  end

  def update_billing_detail(attributes)
    billable.create_billing_detail(attributes) unless billable.billing_detail
    billable.billing_detail.update(attributes)
  end
end
