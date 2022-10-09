# == Schema Information
#
# Table name: products
#
#  id                               :bigint           not null, primary key
#  allow_sessions_selection         :boolean          default(FALSE)
#  cpf_training_url                 :string
#  deprecated                       :boolean          default(FALSE)
#  display_price_kind               :string           default("price_without_tax")
#  funding                          :string
#  learning_item_type               :string
#  only_show_in_available_languages :boolean          default(FALSE)
#  order                            :integer
#  price_cents                      :integer          default(0)
#  price_recurring_interval         :string
#  price_without_tax_cents          :integer
#  publication_status               :string           default("draft")
#  ranking_percentage               :integer
#  sessions_selection_mode          :string
#  stripe_checkout_mode             :string           default("payment")
#  stripe_payment_mode              :string           default("test")
#  stripe_product_description       :string
#  stripe_product_name              :string
#  user_deactivation_period_in_days :integer
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  account_id                       :bigint
#  learning_item_id                 :integer
#  stripe_live_price_id             :string
#  stripe_live_product_id           :string
#  stripe_test_price_id             :string
#  stripe_test_product_id           :string
#
# Indexes
#
#  index_products_on_account_id  (account_id)
#
class Product < ApplicationRecord
  attr_accessor :valid_credits_count

  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'
  monetize :price_cents
  monetize :price_without_tax_cents
  validates :price_without_tax_cents, numericality: { greater_than: 50 }, allow_nil: true,
                                      unless: :stripe_checkout_mode_free?
  validates :price_cents, numericality: { greater_than: 50 }, allow_nil: true, unless: :stripe_checkout_mode_free?
  acts_as_tenant(:account)
  default_scope { order(order: :asc) }
  belongs_to :account
  include ProductRepository
  include Argumentable
  include MoneyRails::ActionViewExtension
  include CacheSupport
  include PublishableSupport
  include ProductInformationsSupport
  include SeoSupport
  include Learnable
  include StripeProductSupport
  has_many :products_sessions, dependent: :destroy
  has_many :sessions, through: :products_sessions, dependent: :destroy
  has_many :invoice_items, dependent: :nullify
  has_many :payment_links_products, dependent: :destroy
  has_many :payment_links, through: :payment_links_products, dependent: :destroy
  has_many :frequently_asked_questions_products, dependent: :destroy
  has_many :frequently_asked_questions, through: :frequently_asked_questions_products
  has_many :registrations, dependent: :nullify
  has_many :languages_products, dependent: :destroy
  has_many :languages, through: :languages_products
  has_many :products_testimonials, dependent: :destroy
  has_many :organization_credits, dependent: :destroy
  has_many :testimonials, through: :products_testimonials
  has_one :program_through_session, through: :session, class_name: 'Program'
  has_one :author, through: :program
  # handles many to many recommandations
  has_many :program_learning_items_skills, lambda {
                                             where(visible: true)
                                           }, through: :program, source: :learning_items_skills
  has_many :program_skills, through: :program_learning_items_skills, source: :skill
  has_many :group_learning_items_skills, -> { where(visible: true) }, through: :group, source: :learning_items_skills
  has_many :group_skills, through: :group_learning_items_skills, source: :skill
  has_many :recommendable_products_recommended_products, foreign_key: :recommendable_product_id
  has_many :recommended_products, through: :recommendable_products_recommended_products
  enum stripe_checkout_mode: { payment: 'payment', subscription: 'subscription', free: 'free' },
       _prefix: :stripe_checkout_mode
  enum display_price_kind: { price_without_tax: 'price_without_tax', price_with_tax: 'price_with_tax' },
       _prefix: :display_price_kind
  enum price_recurring_interval: { day: 'day', week: 'week', month: 'month', year: 'year' },
       _prefix: :price_recurring_interval

  enum stripe_payment_mode: { test: 'test', live: 'live' },
       _prefix: :stripe_payment_mode
  enum sessions_selection_mode: {
    automatic_earliest_start_date_with_future_end_date: 'automatic_earliest_start_date_with_future_end_date',
    automatic_next_earliest_future_start_date: 'automatic_next_earliest_future_start_date',
    display_sessions_with_future_end_date: 'display_sessions_with_future_end_date',
    display_sessions_with_future_start_date: 'display_sessions_with_future_start_date',
    custom: 'custom'
  }, _prefix: :sessions_selection_mode
  enum funding: { cpf: 'cpf' }, _prefix: :funding

  scope :with_session, -> { where(item_type: 'Session') }
  scope :with_group, -> { where(item_type: 'Session') }
  scope :with_program, -> { where(item_type: 'Program') }
  scope :from_auto_sync_accounts, -> { joins(:account).where(account: { auto_sync: true }) }
  scope :published_in_at_least_one_language, lambda {
                                               joins(:string_translations)
                                                 .where(
                                                   string_translations: {
                                                     key: 'publication_status',
                                                     value: 'published'
                                                   }
                                                 )
                                             }

  scope :with_session_future, lambda {
                                joins(:session).with_session.where('(sessions.lms_data::jsonb->> ?) > ?', 'endDate', Time.now)
                              }

  scope :for_sale, -> { where(deprecated: false) }
  scope :ordered_by_language, lambda { |lang|
                                left_outer_joins(languages_products: :language).order(Arel.sql("languages.code = '#{lang}' DESC"))
                              }

  def skills
    return group_skills if learning_item.is_a?(Group)

    return program_skills if learning_item.is_a?(Program)
  end

  def should_display_sessions_selector?
    sessions_selection_mode_display_sessions_with_future_end_date? ||
      sessions_selection_mode_display_sessions_with_future_start_date? ||
      sessions_selection_mode_custom?
  end

  def automatic_session_selection
    program && !allow_sessions_selection
  end

  # RAW SQL IF THIS DOESNT WORK
  def unpublish!
    Mobility::Backends::ActiveRecord::KeyValue::StringTranslation.where(
      key: 'publication_status',
      translatable_type: 'Product',
      translatable_id: id
    ).update(value: 'draft')
  end

  def categories_for_gtm
    learning_item.categories_for_gtm
  end

  def self.sum_price_without_tax(products)
    products.reduce(0) do |total, product|
      product_cost = 0
      product_cost = product.price_without_tax_cents unless product.stripe_checkout_mode_free?
      total + product_cost
    end
  end

  def self.present_fundings
    fundings.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.product.fundings.#{k}"
      end
    end
  end

  def self.present_sessions_selection_modes
    sessions_selection_modes.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.product.sessions_selection_modes.#{k}"
      end
    end
  end

  def self.present_display_price_kinds
    display_price_kinds.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.product.display_price_kinds.#{k}"
      end
    end
  end

  def self.present_stripe_checkout_modes_select
    stripe_checkout_modes.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.product.stripe_checkout_modes.#{k}"
      end
    end
  end

  def self.present_price_recurring_interval
    price_recurring_intervals.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.product.price_recurring_intervals.#{k}"
      end
    end
  end

  def self.present_stripe_payment_modes
    stripe_payment_modes.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.product.stripe_payment_modes.#{k}"
      end
    end
  end

  def yunoo_title_with_default
    return yunoo_title if yunoo_title.present?

    return learning_item.name if program || group

    return session.program.name if session
  end

  # Override again the to_param method to provide conditional support for friendly id
  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? (id && id.to_s) : super
  end

  def self.published_available_languages_cached(tenant)
    return Language.in_published_products(I18n.locale) unless tenant

    data = Rails.cache.fetch(default_cache_key)
    if data.blank?
      data = Language.in_published_products(I18n.locale)
      Rails.cache.write(default_cache_key, data)
    end
    data
  end

  def next_open_for_registrations_session
    @next_open_for_registrations_session ||= available_sessions&.first
  end

  def learning_item_global_id
    case learning_item_type
    when 'Program'
      next_open_for_registrations_session.to_global_id.to_s
    when 'Group'
      group.to_global_id.to_s
    end
  end

  def sessions_selection_mode_automatic?
    sessions_selection_mode_automatic_earliest_start_date_with_future_end_date? ||
      sessions_selection_mode_automatic_next_earliest_future_start_date?
  end

  def open_for_registrations_session_presenter
    if program && sessions_selection_mode_automatic?
      session = next_open_for_registrations_session
      return I18n.t('activerecord.attributes.program.no_available_open_session') unless session

      "#{I18n.t('views.sessions.from')} \
      #{Date.parse(session.startDate).strftime('%d/%m/%Y')} \
       #{I18n.t('views.sessions.to')} \
       #{Date.parse(session.endDate).strftime('%d/%m/%Y')}"
    else
      'NOT APPLICABLE'
    end
  end

  def available_sessions
    @available_sessions ||= case sessions_selection_mode
                            when 'automatic_earliest_start_date_with_future_end_date'
                              [program.sessions.future_end_date.ordered_by_start_date.available_seats&.first]
                            when 'automatic_next_earliest_future_start_date'
                              [program.sessions.future_start_date.ordered_by_start_date.available_seats&.first]
                            when 'display_sessions_with_future_end_date'
                              program.sessions.future_end_date.ordered_by_start_date.available_seats
                            when 'display_sessions_with_future_start_date'
                              program.sessions.future_start_date.ordered_by_start_date.available_seats
                            when 'custom'
                              sessions.ordered_by_start_date.available_seats
                            else
                              program.sessions.future_end_date.ordered_by_start_date.available_seats
                            end
  end

  def build_for_gtm
    {
      item_id: id,
      item_name: yunoo_title,
      currency: account.shop.currency,
      price: price_cents,
      item_category: categories_for_gtm,
      quantity: 1
    }
  end

  def build_free_product_for_gtm
    [
      {
        item_id: id,
        item_name: yunoo_title,
        currency: account.shop.currency,
        item_category: categories_for_gtm,
        free: true,
        price: 0,
        quantity: 1
      }
    ]
  end
end
