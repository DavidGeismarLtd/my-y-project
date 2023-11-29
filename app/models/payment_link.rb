# == Schema Information
#
# Table name: payment_links
#
#  id                      :bigint           not null, primary key
#  cancel_url              :string
#  description             :text
#  name                    :string
#  post_payment_action     :string
#  remainder_to_pay_cents  :integer
#  status                  :string           default("pending"), not null
#  success_url             :string
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  account_id              :bigint           not null
#  organization_id         :bigint
#  registration_request_id :bigint
#  user_id                 :bigint           not null
#
# Indexes
#
#  index_payment_links_on_account_id               (account_id)
#  index_payment_links_on_organization_id          (organization_id)
#  index_payment_links_on_registration_request_id  (registration_request_id)
#  index_payment_links_on_user_id                  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (registration_request_id => registration_requests.id)
#  fk_rails_...  (user_id => users.id)
#
class PaymentLink < ApplicationRecord
  # Define the constant before including the LearnablesSupport module

  def self.learnable_joined_association
    :learning_items_payment_links
  end
  has_many :learning_items_payment_links, dependent: :destroy


  include Tenantable
  include LearnablesSupport  
  
  

  belongs_to :user
  belongs_to :organization, optional: true
  belongs_to :registration_request, optional: true


  include LineItemableSupport
  has_one :payment_transaction, dependent: :destroy

  enum status: { pending: 'pending', paid: 'paid', canceled: 'canceled' }, _prefix: :status
  
  def learning_items
    learning_items_payment_links.map(&:learning_item)
  end
end

