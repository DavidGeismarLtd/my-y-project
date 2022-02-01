# == Schema Information
#
# Table name: payment_links
#
#  id          :bigint           not null, primary key
#  cancel_url  :string
#  description :text
#  email       :string
#  locale      :string           default("fr")
#  name        :string
#  success_url :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_payment_links_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class PaymentLink < ApplicationRecord
  acts_as_tenant(:account)
  validates :name, :description, presence: true
  validates :products, presence: true
  validate :products_title_are_defined_in_default_locale
  validates :cancel_url, format: URI::DEFAULT_PARSER.make_regexp(%w[http https]), allow_blank: true
  validates :success_url, format: URI::DEFAULT_PARSER.make_regexp(%w[http https]), allow_blank: true
  belongs_to :account
  has_many :payment_links_products, dependent: :destroy
  has_many :products, through: :payment_links_products

  def products_title_are_defined_in_default_locale
    unless products.map { |product| product.item.send("yunoo_title_#{account.default_locale}") }.all?
      errors.add(
        :products,
        :define_products_title_at_least_in_default_lang
      )
    end
  end

  def payment_link_url
    Rails.application.routes.url_helpers.payment_link_checkout_url(
      self,
      host: account.domain,
      domain: account.domain,
      subdomain: account.subdomain,
      port: Rails.env.development? ? 3000 : nil
    )
  end

  def success_url_with_default
    return success_url if success_url.present?

    Rails
      .application
      .routes
      .url_helpers
      .thank_you_url(
        locale: I18n.locale,
        host: account.domain,
        domain: account.domain,
        subdomain: account.subdomain,
        port: Rails.env.development? ? 3000 : nil
      )
  end

  def cancel_url_with_default
    return cancel_url if cancel_url.present?

    Rails
      .application
      .routes
      .url_helpers
      .cart_url(
        locale: I18n.locale,
        host: account.domain,
        domain: account.domain,
        subdomain: account.subdomain,
        port: Rails.env.development? ? 3000 : nil
      )
  end
end
