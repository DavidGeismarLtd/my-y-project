# == Schema Information
#
# Table name: products
#
#  id                               :bigint           not null, primary key
#  deprecated                       :boolean          default(FALSE)
#  learning_item_type               :string
#  only_show_in_available_languages :boolean          default(FALSE)
#  order                            :integer
#  price_cents                      :integer          default(0), not null
#  price_recurring_interval         :string
#  publication_status               :string           default("draft")
#  stripe_checkout_mode             :string           default("payment")
#  stripe_product_description       :string
#  stripe_product_name              :string
#  user_deactivation_period_in_days :integer
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  account_id                       :bigint
#  learning_item_id                 :integer
#  stripe_price_id                  :string
#  stripe_product_id                :string
#
# Indexes
#
#  index_products_on_account_id  (account_id)
#
class Product < ApplicationRecord
  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'
  monetize :price_cents
  acts_as_tenant(:account)
  # TODO: reactivate after migration pass
  # default_scope { order(order: :asc) }
  belongs_to :account
  include MoneyRails::ActionViewExtension
  include CacheSupport
  include PublishableSupport
  include ProductInformationsSupport
  include SeoSupport
  include Learnable
  include StripeProductSupport
  has_many :registrations, dependent: :nullify
  has_many :languages_products, dependent: :destroy
  has_many :languages, through: :languages_products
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

  enum price_recurring_interval: { day: 'day', week: 'week', month: 'month', year: 'year' },
       _prefix: :price_recurring_interval

  scope :with_session, -> { where(item_type: 'Session') }
  scope :with_group, -> { where(item_type: 'Session') }
  scope :with_program, -> { where(item_type: 'Program') }
  scope :with_session_future, lambda {
                                joins(:session).with_session.where('(sessions.lms_data::jsonb->> ?) > ?', 'endDate', Time.now)
                              }
  scope :with_session_subscription_mode_unique_program_and_future_end_date_sessions, lambda {
                                                                                       joins(program: :sessions).where('(sessions.lms_data::jsonb->> ?) > ?', 'endDate', Time.now).where('program.session_subscription_mode' => %w[unique])
                                                                                     }
  scope :for_sale, -> { where(deprecated: false) }
  scope :with_session_future_or_unique_program_with_future_sessions, lambda {
                                                                       with_session_future + with_session_subscription_mode_unique_program_and_future_end_date_sessions
                                                                     }
  scope :ordered_by_language, lambda { |lang|
                                left_outer_joins(languages_products: :language).order(Arel.sql("languages.code = '#{lang}' DESC"))
                              }

  def skills
    return group_skills if learning_item.is_a?(Group)

    return program_skills if learning_item.is_a?(Program)
  end

  def associated_session
    return learning_item if learning_item.is_a?(Session)

    if learning_item.is_a?(Program) && learning_item.session_subscription_mode_unique?
      learning_item.open_for_registrations_session
    end
  end

  def categories_for_gtm
    learning_item.categories_for_gtm
  end

  def self.published_available_languages_cached(tenant)
    data = Rails.cache.fetch(default_cache_key) if tenant
    if data.blank?
      data = Language.in_published_products(tenant)
      Rails.cache.write(default_cache_key, data) if tenant
    end

    data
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

  # registration should only be associated to a session or a group
  # but product can also be associated to Program
  def learning_item_for_registration
    return learning_item unless program

    program.open_for_registrations_session
  end

  # Override again the to_param method to provide conditional support for friendly id
  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? (id && id.to_s) : super
  end

  def yunoo_title_with_default
    return yunoo_title if yunoo_title.present?

    return learning_item.name if program || group

    return session.program.name if session
  end

  def self.published_available_languages_cached(tenant)
    data = Rails.cache.fetch(default_cache_key) if tenant
    if data.blank?
      data = Language.in_published_products(tenant)
      Rails.cache.write(default_cache_key, data) if tenant
    end

    data
  end

  # registration should only be associated to a session or a group
  # but product can also be associated to Program
  def learning_item_for_registration
    return learning_item unless program

    program.open_for_registrations_session
  end

  # Override again the to_param method to provide conditional support for friendly id
  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? (id && id.to_s) : super
  end

  def self.published_available_languages_cached(tenant)
    data = Rails.cache.fetch(default_cache_key) if tenant
    if data.blank?
      data = Language.in_published_products(tenant)
      Rails.cache.write(default_cache_key, data) if tenant
    end

    data
  end

  # registration should only be associated to a session or a group
  # but product can also be associated to Program
  def learning_item_for_registration
    return learning_item unless program

    program.open_for_registrations_session
  end

  def learning_item_global_id
    case learning_item_type
    when 'Program'
      program.open_for_registrations_session.to_global_id.to_s
    when 'Group'
      group.to_global_id.to_s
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
        price: 0,
        quantity: 1
      }
    ]
  end

  # Override again the to_param method to provide conditional support for friendly id
  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? (id && id.to_s) : super
  end
end
