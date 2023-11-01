# == Schema Information
#
# Table name: quotes
#
#  id              :bigint           not null, primary key
#  city            :string
#  company_name    :string
#  country         :string
#  email           :string
#  first_name      :string
#  last_name       :string
#  line_1          :string
#  line_2          :string
#  phone           :string
#  phone_number    :string
#  postal_code     :string
#  status          :string
#  stripe_data     :jsonb
#  tax_number      :string
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  stripe_quote_id :string
#  user_id         :bigint
#
# Indexes
#
#  index_quotes_on_account_id  (account_id)
#  index_quotes_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class Quote < ApplicationRecord
  include Tenantable
  has_many :line_items, dependent: :destroy
  accepts_nested_attributes_for :line_items, reject_if: :all_blank, allow_destroy: true
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone_number, presence: true
  validates :company_name, presence: true
  belongs_to :user
  has_one :invoice
  enum status: { draft: 'draft', open: 'open', sent: 'sent', accepted: 'accepted', declined: 'declined' }

  # attach pdf
  has_one_attached :pdf
  def customer_full_name
    "#{first_name} #{last_name}"
  end
end
