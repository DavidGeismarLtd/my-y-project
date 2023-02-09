# == Schema Information
#
# Table name: products
#
#  id                               :bigint           not null, primary key
#  cpf_training_url                 :string
#  display_price_kind               :string           default("price_without_tax")
#  duration_in_hours                :integer          default(0)
#  duration_in_minutes              :integer          default(0)
#  funding                          :string
#  learning_item_type               :string
#  only_show_in_available_languages :boolean          default(FALSE)
#  order                            :integer
#  price_cents                      :integer          default(0)
#  price_recurring_interval         :string
#  price_without_tax_cents          :integer          default(0)
#  ranking_percentage               :integer
#  sessions_selection_mode          :string           default("automatic_earliest_start_date_with_future_end_date")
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
  include AssociatedGroupsSupport
  include ProductRepository
  include Argumentable
  include MoneyRails::ActionViewExtension
  include CacheSupport
  include PublishableSupport
  include ProductInformationsSupport
  include SeoSupport
  include Learnable
  include StripeProductSupport
  include ProductGtmSupport
  include Tenantable
  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'.freeze

  attr_accessor :valid_credits_count

  present_select_options(
    :funding,
    :sessions_selection_mode,
    :display_price_kind,
    :stripe_checkout_mode,
    :price_recurring_interval,
    :stripe_payment_mode,
    :publication_status
  )

  monetize :price_cents
  monetize :price_without_tax_cents

  validates :price, numericality: { greater_than_or_equal_to: 0 }, if: :purchasable?
  validates :price_without_tax, numericality: { greater_than: 0 }, if: :purchasable?
  validates_numericality_of :duration_in_hours, greater_than_or_equal_to: 0, allow_blank: true
  validates_numericality_of :duration_in_minutes, greater_than_or_equal_to: 0, less_than_or_equal_to: 60,
                                                  alow_blank: true

  default_scope { order(order: :asc) }
  has_many :tickets, dependent: :nullify
  has_many :products_path_sessions, dependent: :destroy
  has_many :path_sessions, through: :products_path_sessions
  has_many :products_sessions, dependent: :destroy
  has_many :categories_products, dependent: :destroy
  has_many :categories, through: :categories_products
  has_many :sessions, through: :products_sessions
  has_many :invoice_items, dependent: :nullify
  has_many :frequently_asked_questions_products, dependent: :destroy
  has_many :frequently_asked_questions, through: :frequently_asked_questions_products
  has_many :registrations, dependent: :nullify
  has_many :languages_products, dependent: :destroy
  has_many :languages, through: :languages_products
  has_many :products_testimonials, dependent: :destroy
  has_many :organization_credits, dependent: :destroy
  has_many :testimonials, through: :products_testimonials
  has_one :author, through: :program
  # START this should probably be refactored
  has_many :path_learning_items_skills, lambda {
    where(visible: true)
  }, through: :path, source: :learning_items_skills
  has_many :program_learning_items_skills, lambda {
                                             where(visible: true)
                                           }, through: :program, source: :learning_items_skills
  has_many :program_skills, through: :program_learning_items_skills, source: :skill

  has_many :path_learning_items_skills, -> { where(visible: true) }, through: :path, source: :learning_items_skills
  has_many :path_skills, through: :path_learning_items_skills, source: :skill

  has_many :group_learning_items_skills, -> { where(visible: true) }, through: :group, source: :learning_items_skills
  has_many :group_skills, through: :group_learning_items_skills, source: :skill
  has_many :path_skills, through: :path_learning_items_skills, source: :skill
  # END into the skillable module ?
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

  scope :with_programs_with_future_end_date_sessions, -> { joins(program: :future_end_date_sessions) }
  scope :with_paths_with_future_end_date_sessions, -> { joins(path: :future_end_date_sessions) }
  scope :with_paths_or_programs_with_future_end_date_sessions, lambda {
    where(id: Product.with_programs_with_future_end_date_sessions.pluck(:id))
      .or(
        Product.where(id: Product.with_paths_with_future_end_date_sessions.pluck(:id))
      ).distinct
  }
  scope :from_auto_sync_accounts, -> { joins(:account).where(account: { auto_sync: true }) }
  scope :ordered_by_language, lambda { |lang|
    left_outer_joins(languages_products: :language).order(Arel.sql("languages.code = '#{lang}' DESC"))
  }

  def self.show_page_associations
    [
      { image_cover_attachment: :blob },
      {
        path: {
          author: [
            { avatar_attachment: :blob },
            :string_translations
          ]
        }
      },
      {
        program: {
          author: [
            { avatar_attachment: :blob },
            :string_translations
          ]
        }
      },
      { program: { skills: :string_translations } },
      { group: { skills: :string_translations } },
      { path: { skills: :string_translations } },
      :languages,
      :string_translations,
      :learning_item
    ]
  end

  def self.index_page_associations
    [
      :string_translations,
      { image_cover_attachment: :blob },
      :languages,
      :program_skills,
      :path_skills,
      { author: [
        { avatar_attachment: :blob },
        :string_translations
      ] }
    ]
  end

  def learning_item_global_id
    case learning_item_type
    when 'Program', 'Path'
      next_open_for_registrations_session&.to_global_id&.to_s
    when 'Group'
      group.to_global_id.to_s
    end
  end

  def available_sessions
    return [] unless learning_item.sessionable?

    case sessions_selection_mode
    when 'automatic_next_earliest_future_start_date' || 'display_sessions_with_future_start_date'
      learning_item.sessions.future_start_date.order_by_start_date_asc.available_seats
    when 'custom'
      sessions.order_by_start_date_asc.available_seats
    else
      learning_item.sessions.future_end_date.order_by_start_date_asc.available_seats
    end
  end

  def skills
    return group_skills if learning_item.is_a?(Group)

    return program_skills if learning_item.is_a?(Program)

    return path_skills if learning_item.is_a?(Path)

    []
    # return path_skills if learning_item.is_a?(Path)
  end

  def should_display_sessions_selector?
    sessions_selection_mode_display_sessions_with_future_end_date? ||
      sessions_selection_mode_display_sessions_with_future_start_date? ||
      sessions_selection_mode_custom?
  end

  def purchasable?
    %w[payment subscription].include?(stripe_checkout_mode)
  end

  # RAW SQL IF THIS DOESNT WORK
  def unpublish!
    Mobility::Backends::ActiveRecord::KeyValue::StringTranslation.where(
      key: 'publication_status',
      translatable_type: 'Product',
      translatable_id: id
    ).update(value: 'draft')
  end

  def self.sum_price_without_tax(products)
    products.reduce(0) do |total, product|
      product_cost = 0
      product_cost = product.price_without_tax_cents unless product.stripe_checkout_mode_free?
      total + product_cost
    end
  end

  # Override again the to_param method to provide conditional support for friendly id
  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? id&.to_s : super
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

  def sessions_selection_mode_automatic?
    sessions_selection_mode_automatic_earliest_start_date_with_future_end_date? ||
      sessions_selection_mode_automatic_next_earliest_future_start_date?
  end

  def categories_for_gtm
    learning_item.categories_for_gtm
  end

  def open_for_registrations_session_presenter
    if learning_item.sessionable? && sessions_selection_mode_automatic?
      unless next_open_for_registrations_session
        return I18n.t('activerecord.attributes.program.no_available_open_session')
      end

      next_open_for_registrations_session.yunoo_title
    else
      'NOT APPLICABLE'
    end
  end
end
