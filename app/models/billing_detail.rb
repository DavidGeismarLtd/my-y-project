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

  # Validations for creation
  validates :billable, :billable_kind, presence: true
  validates :company_name, presence: true, if: -> { billable_kind_company? }, on: :create
  validates :first_name, :last_name, presence: true, if: -> { billable_kind_individual? }, on: :create

  # Validations for update
  validates :line_1, :city, :country, :postal_code, presence: true, on: :update
  validates :current_increment, numericality: { greater_than_or_equal_to: 0 }, on: :update

  with_options if: -> { billable_kind_individual? } do
    validate :name_presence
    # to_phone potentially create special validation for to_phone for the invoice form
    validates :email, presence: true
  end

  with_options if: -> { billable_kind_company? }, on: :update do
    validates :company_name, :contact_email, :contact_first_name, :contact_last_name, :contact_phone, presence: true
  end

  enum billable_kind: { individual: 'individual', company: 'company' }, _prefix: true

  after_update do
    # if changes to billing details let's update stripe customer
    if account.payment_processor_stripe?
      update_stripe_customer if should_update_stripe_customer?
    elsif account.payment_processor_paystack?
      update_paystack_customer if should_update_paystack_customer?
    end
  end

  def should_update_stripe_customer?
    return false if Rails.env.test?

    return false unless account.payment_processor_stripe? && account.stripe_active

    return true if billable.stripe_live_customer_id.blank? || billable.stripe_test_customer_id.blank?

    saved_change_to_line_1? ||
      saved_change_to_city? ||
      saved_change_to_country? ||
      saved_change_to_postal_code? ||
      saved_change_to_phone? ||
      saved_change_to_email? ||
      saved_change_to_first_name? ||
      saved_change_to_last_name? ||
      saved_change_to_company_name? ||
      saved_change_to_contact_email? ||
      saved_change_to_contact_first_name? ||
      saved_change_to_contact_last_name? ||
      saved_change_to_contact_phone? ||
      saved_change_to_tax_number? ||
      saved_change_to_company_number?
  end

  def should_update_paystack_customer?
    return false if Rails.env.test?

    return false unless account.payment_processor_paystack? && account.paystack_active

    return true if billable.paystack_live_customer_id.blank? || billable.paystack_test_customer_id.blank?

    saved_change_to_line_1? ||
      saved_change_to_city? ||
      saved_change_to_country? ||
      saved_change_to_postal_code? ||
      saved_change_to_phone? ||
      saved_change_to_email? ||
      saved_change_to_first_name? ||
      saved_change_to_last_name? ||
      saved_change_to_company_name? ||
      saved_change_to_contact_email? ||
      saved_change_to_contact_first_name? ||
      saved_change_to_contact_last_name? ||
      saved_change_to_contact_phone? ||
      saved_change_to_tax_number? ||
      saved_change_to_company_number?
  end

  def update_paystack_customer
    %w[test live].each do |mode|
      next unless account.global_config.payment_processor_credentials_present?('paystack', mode)

      ::Paystack::FindOrCreateCustomerService.call(billable:, paystack_mode: mode)
    end
  end

  def update_stripe_customer
    # at the moment stripe_customer_id is attached to billable
    # in the future we might need to move it to billing details

    %w[live test].each do |mode|
      ::Stripe::FindOrCreateCustomerService.call(billable:, stripe_mode: mode)
    end
  end

  def name_presence
    return unless name.blank? && (first_name.blank? || last_name.blank?)

    errors.add(:base, 'Either to_full_name or both to_first_name and to_last_name must be present')
  end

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

  def billable_phone
    if billable_kind_company?
      contact_phone
    else
      phone
    end
  end

  def billable_email
    if billable_kind_company?
      contact_email
    else
      email
    end
  end

  def billable_name
    if billable_kind_company?
      company_name
    else
      "#{first_name} #{last_name}"
    end
  end
end
