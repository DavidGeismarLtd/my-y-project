# == Schema Information
#
# Table name: payment_transactions
#
#  id                                :bigint           not null, primary key
#  application_fee_amount            :integer
#  mode                              :string
#  paystack_data                     :jsonb
#  paystack_payment_page             :jsonb
#  stripe_checkout_session           :jsonb            not null
#  stripe_payment_intent             :jsonb
#  total_discount_cents              :integer          default(0), not null
#  total_tax_cents                   :integer          default(0), not null
#  total_with_tax_and_discount_cents :integer          default(0), not null
#  total_with_tax_cents              :integer
#  total_without_tax_cents           :integer          default(0), not null
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  account_id                        :bigint           not null
#  organization_id                   :bigint
#  payment_link_id                   :bigint
#  paystack_event_id                 :bigint
#  shop_id                           :bigint           not null
#  stripe_checkout_session_id        :string
#  stripe_event_id                   :bigint
#  user_id                           :bigint
#
# Indexes
#
#  index_payment_transactions_on_account_id                  (account_id)
#  index_payment_transactions_on_organization_id             (organization_id)
#  index_payment_transactions_on_payment_link_id             (payment_link_id)
#  index_payment_transactions_on_paystack_event_id           (paystack_event_id)
#  index_payment_transactions_on_shop_id                     (shop_id)
#  index_payment_transactions_on_stripe_checkout_session_id  (stripe_checkout_session_id)
#  index_payment_transactions_on_stripe_event_id             (stripe_event_id) UNIQUE
#  index_payment_transactions_on_user_id                     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (payment_link_id => payment_links.id)
#  fk_rails_...  (paystack_event_id => paystack_events.id)
#  fk_rails_...  (shop_id => shops.id)
#  fk_rails_...  (stripe_event_id => stripe_events.id)
#  fk_rails_...  (user_id => users.id)
#

class PaymentTransaction < ApplicationRecord
  include Tenantable
  monetize(
    :total_with_tax_and_discount_cents,
    :total_with_tax_cents,
    :total_without_tax_cents,
    :total_tax_cents,
    :total_discount_cents
  )
  belongs_to :shop
  belongs_to :user, optional: true
  belongs_to :stripe_event, optional: true
  belongs_to :paystack_event, optional: true
  belongs_to :organization, optional: true
  belongs_to :payment_link, optional: true
  has_one :invoice, dependent: :destroy, as: :originator
  has_many :registrations, dependent: :nullify
  has_one :subscription, dependent: :destroy
  has_one :refund, dependent: :destroy
  has_many :organization_credits, dependent: :destroy
  has_many :application_fee_refunds, dependent: :destroy
  has_many :training_budget_transactions, dependent: :destroy
  enum mode: { test: 'test', live: 'live' }, _prefix: :mode
  scope :live, -> { where(mode: 'live') }

  validates :stripe_event_id, uniqueness: true, allow_nil: true
  validates :paystack_event_id, uniqueness: true, allow_nil: true

  def self.avg_total_with_tax
    live.pluck(:total_with_tax_cents).reduce(:+) / live.count
  end

  def total_amount_with_tax
    if account.payment_processor_stripe?
      ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['amount_total'].to_i / 100)
    elsif account.payment_processor_paystack?
      ActionController::Base.helpers.humanized_money_with_symbol(paystack_data['amount'] / 100)
    end
  end

  def total_amount_without_tax
    if account.payment_processor_stripe?
      ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['amount_subtotal'].to_i / 100)
    elsif account.payment_processor_paystack?
      ActionController::Base.helpers.humanized_money_with_symbol(paystack_data['amount'] / 100)
    end
  end

  def total_amount_tax
    if account.payment_processor_stripe?
      ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['total_details']['amount_tax'].to_i / 100)
    elsif account.payment_processor_paystack?
      ActionController::Base.helpers.humanized_money_with_symbol(0)
    end
  end

  def total_amount_discount
    if account.payment_processor_stripe?
      ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['total_details']['amount_discount'].to_i / 100)
    elsif account.payment_processor_paystack?
      ActionController::Base.helpers.humanized_money_with_symbol(0)
    end
  end

  def build_products_for_gtm
    # pass index + pass discount potentially
    products.map do |product|
      {
        item_id: product.id,
        item_name: product.yunoo_title,
        currency: product.account.default_currency_code,
        item_category: product.categories_for_gtm,
        price: product.default_price_without_tax_cents / 100.0,
        quantity: 1
      }
    end
  end

  def discount_coupons
    if account.payment_processor_stripe?
      return unless stripe_checkout_session['line_items']

      stripe_checkout_session['line_items']['data'].map do |line_item|
        next unless line_item['discounts']

        line_item['discounts'].map do |discount|
          coupon = discount['discount'].try(:[], 'coupon')
          "name: #{coupon['name']}, duration : #{coupon['duration']}, id: #{coupon['id']}" if coupon
        end
      end.join(', ')
    elsif account.payment_processor_paystack?
      'NOT IMPLEMENTED'
    end
  end

  def lms_learning_item_names
    registrations.map do |registration|
      registration.learning_item.lms_name
    end.join(', ')
  end

  def stripe_charge_ids
    if account.payment_processor_stripe?
      return unless stripe_payment_intent.try(:[], 'charges')

      stripe_payment_intent['charges']['data'].map do |charge|
        charge['id']
      end.join(', ')
    elsif account.payment_processor_paystack?
      'NOT IMPLEMENTED'
    end
  end

  def mode
    if account.payment_processor_stripe?
      if stripe_checkout_session['id'].starts_with?('cs_live')
        'live'
      else
        'test'
      end
    elsif account.payment_processor_paystack?
      'test'
    end
  end

  def product_names
    products.map(&:yunoo_title).join(', ')
  end

  def products
    Product.where(
      id: product_ids
    )
  end

  def product_ids
    if account.payment_processor_stripe?
      unless stripe_checkout_session['metadata']['product_ids'] || stripe_checkout_session['metadata']['products']
        return
      end

      stripe_checkout_session['metadata']['product_ids'] || JSON.parse(stripe_checkout_session['metadata']['products']).pluck('product_id').join(', ')
    elsif account.payment_processor_paystack?
      return unless paystack_data['metadata']['product_ids'] || paystack_data['metadata']['products']

      paystack_data['metadata']['product_ids'] || JSON.parse(paystack_data['metadata']['products']).pluck('product_id').join(', ')
    end
  end

  def formatted_general_details
    "#{mode} - #{created_at.strftime('%d/%m/%Y %H:%M:%S')} - #{total_amount_with_tax} - #{total_amount_without_tax} - #{total_amount_tax} - #{total_amount_discount} - #{product_names} - #{lms_learning_item_names} - #{stripe_charge_ids} - #{discount_coupons} - #{stripe_checkout_session['id']}"
  end

  def line_items
    if account.payment_processor_stripe?
      stripe_checkout_session['line_items']['data']
    elsif account.payment_processor_paystack?
      []
    end
  end
end
