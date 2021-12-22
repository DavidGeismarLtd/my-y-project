# frozen_string_literal: true

# == Schema Information
#
# Table name: programs
#
#  id                        :bigint           not null, primary key
#  default_lms_image         :jsonb            not null
#  description               :text
#  duration_in_hours         :integer          default(0)
#  duration_in_minutes       :integer          default(0)
#  goals                     :text
#  header_video              :string
#  headline                  :string
#  lms_data                  :jsonb            not null
#  lms_title                 :string
#  meta_description          :text
#  og_description            :text
#  og_title                  :string
#  publication_status        :string           default("draft")
#  seo_title                 :string
#  session_subscription_mode :string           default("unique")
#  slug                      :string
#  upcoming_date             :date
#  yunoo_title               :string
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  author_id                 :bigint
#  program_recommandation_id :integer
#
# Indexes
#
#  index_programs_on_account_id                 (account_id)
#  index_programs_on_author_id                  (author_id)
#  index_programs_on_lms_data                   (lms_data) USING gin
#  index_programs_on_program_recommandation_id  (program_recommandation_id)
#  index_programs_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (author_id => authors.id)
#
class Program < ApplicationRecord
  extend FriendlyId
  include CacheSupport
  include MoneyRails::ActionViewExtension

  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'
  PUBLICATION_STATUS_ORDER = %i[published draft upcoming]
  friendly_id :yunoo_title, use: :scoped, scope: :account_id
  scope :order_by_publication_status, lambda {
                                        order(Arel.sql(PUBLICATION_STATUS_ORDER.map do |publication_status|
                                                         "publication_status='#{publication_status}' DESC"
                                                       end.join(', ')))
                                      }

  acts_as_tenant(:account)
  belongs_to :account
  include Lms::Program
  store_accessor :lms_data, :name, :elements

  has_and_belongs_to_many :arguments
  has_one_attached :image_cover
  has_one_attached :og_image
  belongs_to :program_recommandation, foreign_key: :program_recommandation_id, class_name: 'Program', optional: true
  belongs_to :author, optional: true

  has_many :products, as: :item, dependent: :destroy
  has_many :languages_programs
  has_many :languages, through: :languages_programs
  has_many :group_items, as: :item, dependent: :destroy
  has_many :tickets, dependent: :nullify
  has_many :sessions, dependent: :destroy
  has_many :registrations, through: :sessions
  has_many :courses_programs, dependent: :destroy
  has_many :courses, through: :courses_programs
  has_many :programs_skills, dependent: :destroy
  has_many :visible_programs_skills, -> { visible }, class_name: 'ProgramsSkill'
  has_many :skills, through: :programs_skills
  has_many :languages_programs, dependent: :destroy
  has_many :languages, through: :languages_programs

  has_many :sessions_with_future_start_date, lambda {
                                               future_start_date.includes([:program, { arguments_sessions: :arguments }])
                                             }, class_name: 'Session'
  has_many :session_with_earliest_future_start_date, lambda {
                                                       future_start_date.order("lms_data ->'startDate' ASC".arel_sql)
                                                     }, class_name: 'Session'
  has_many :session_with_earliest_future_end_date, lambda {
                                                     future_end_date.order("lms_data ->'endDate' ASC".arel_sql)
                                                   }, class_name: 'Session'
  has_many :future_end_date_session_min_price, -> { future_end_date.with_products_by_price_asc }, class_name: 'Session'
  has_many :sessions_with_future_end_date, lambda {
                                             future_end_date.includes(:program, { arguments_sessions: :arguments })
                                           }, class_name: 'Session'
  has_many :sessions_with_future_end_date_with_products, -> { future_end_date_with_products }, class_name: 'Session'
  has_many :sessions_with_future_end_date_without_products, lambda {
                                                              future_end_date_without_products
                                                            }, class_name: 'Session'

  scope :featured, lambda {
    visible.where(featured: true)
  }
  scope :visible, -> { where(publication_status: %w[published upcoming]) }
  scope :with_product, -> { joins(:products) }

  enum publication_status: { published: 'published', upcoming: 'upcoming', draft: 'draft' },
       _prefix: :publication_status
  enum session_subscription_mode: { sliding: 'sliding', unique: 'unique', selectable: 'selectable' },
       _prefix: :session_subscription_mode
  validates :publication_status, inclusion: { in: publication_statuses.keys }
  validates_with EmbeddedVideoValidator
  validate :limit_arguments
  validates :image_cover, content_type: %i[png jpg jpeg], size: {
    less_than: 1.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }

  translates :description, :goals, type: :text, fallback_proc: proc {
                                                                 ActsAsTenant.current_tenant.default_locale.to_sym
                                                               }
  translates :headline, :yunoo_title, type: :string, fallback_proc: proc {
                                                                      ActsAsTenant.current_tenant.default_locale.to_sym
                                                                    }

  with_options(on: %i[published upcoming]) do |published|
    published.validates :duration_in_hours, presence: true
    published.validates_length_of :headline, minimum: 5, maximum: 200, allow_blank: false
    published.validates_length_of :description, minimum: 5, maximum: 900, allow_blank: false
  end
  with_options(on: %i[published draft upcoming]) do |draft|
    draft.validates_length_of :yunoo_title, maximum: 100
    draft.validates_length_of :headline, maximum: 255
  end
  with_options(on: %i[import draft published upcoming]) do |at_import|
    at_import.validates :yunoo_title, :author, presence: true
  end
  store_accessor :lms_data, :name, :elements

  def active_product
    @active_product ||= products.last
  end

  def limit_arguments
    if arguments.count > 4
      errors.add(
        :max_arguments_limit,
        'Vous ne pouvez pas avoir plus de 3 arguments de vente'
      )
    end
  end

  def duration_unit_hours
    if duration_in_hours > 1
      'hours'
    elsif duration_in_hours == 1
      'hour'
    end
  end

  def duration_unit_minutes
    if duration_in_minutes > 1
      'minutes'
    elsif duration_in_minutes == 1
      'minute'
    end
  end

  # SEO defaults chosen based on https://www.thoughtshift.co.uk/pimp-my-serp-are-open-graph-og-tags-more-important-than-meta-data/
  def seo_title_with_default
    return seo_title if seo_title.present?

    yunoo_title[0..60]
  end

  def meta_description_with_default
    return meta_description if meta_description.present?

    ActionView::Base.full_sanitizer.sanitize(description)[0..155]
  end

  def og_title_with_default
    return og_title if og_title.present?

    yunoo_title[0..95]
  end

  def og_description_with_default
    return og_description if og_description.present?

    ActionView::Base.full_sanitizer.sanitize(description)[0..200]
  end

  def og_image_with_default
    return og_image.service_url if og_image.attached?

    image_fallbacks
  end

  def image_fallbacks
    return image_cover.service_url if image_cover.attached?

    return "#{default_lms_image['url']}&w=1200&h=630" if default_lms_image['url'].present?

    DEFAULT_IMG_COVER
  end

  def session_subscription_mode_auto?
    session_subscription_mode_sliding? || session_subscription_mode_unique?
  end

  def self.published_available_languages_cached(tenant)
    data = Rails.cache.fetch(default_cache_key) if tenant
    if data.blank?
      data = Language.in_published_programs(tenant)
      Rails.cache.write(default_cache_key, data) if tenant
    end

    data
  end

  # a program is flagged as upcoming if it's status is upcoming
  # or it is published but has no products associated directly
  # or via a future sessions
  def upcoming?
    publication_status_upcoming? ||
      (publication_status_published? && !direct_or_future_sessions_product?)
  end

  def selectable?
    publication_status_published? &&
      session_subscription_mode_selectable? &&
      direct_or_future_sessions_product?
  end

  def session_subscription_auto_with_no_product?
    active_product.nil? && session_subscription_mode_auto?
  end

  def show_price?
    case session_subscription_mode.to_sym
    when :sliding, :unique
      products.last.present?
    when :selectable
      (products.last.present? && open_for_registrations_session.present?) ||
        future_sessions_with_product?
    end
  end

  def direct_or_future_sessions_product?
    case session_subscription_mode.to_sym
    when :sliding, :unique
      direct_product_with_open_session?
    when :selectable
      direct_product_with_open_session? ||
        future_sessions_with_product?
    end
  end

  def direct_product_with_open_session?
    products.last.present? &&
      open_for_registrations_session.present?
  end

  def open_for_registrations_session_presenter
    session = open_for_registrations_session
    return I18n.t('activerecord.attributes.program.no_available_open_session') unless session

    "#{I18n.t('views.sessions.from')} \
    #{Date.parse(session.startDate).strftime('%d/%m/%Y')} \
     #{I18n.t('views.sessions.to')} \
     #{Date.parse(session.endDate).strftime('%d/%m/%Y')}"
  end

  def open_for_registrations_session
    @open_for_registrations_session ||=
      case session_subscription_mode.to_sym
      when :sliding
        session_with_earliest_future_start_date&.first
      when :unique, :selectable
        session_with_earliest_future_end_date&.first
      end
  end

  def open_for_registrations_sessions
    @open_for_registrations_sessions ||=
      case session_subscription_mode.to_sym
      when :sliding
        session_with_earliest_future_start_date.to_a
      when :unique
        session_with_earliest_future_end_date.to_a
      when :selectable
        sessions_with_future_end_date.includes(:products)
      end
  end

  def price
    active_product&.price || 'NA'
  end

  def price_cents
    active_product&.price_cents || 'NA'
  end

  def short_yunoo_title
    yunoo_title[0..69] if yunoo_title
  end

  def future_sessions_with_product?
    @future_sessions_with_product ||=
      case session_subscription_mode.to_sym
      when :sliding
        sessions_with_future_start_date.joins(:products).present?
      when :unique, :selectable
        sessions_with_future_end_date.joins(:products).present?
      end
  end

  def starting_price
    min_price_session = future_end_date_session_min_price.first
    min_price_session.present? ? min_price_session.products.last.price : price
  end

  def present_publication_status
    I18n.t(
      "activerecord.attributes.program.publication_statuses.#{publication_status}"
    )
  end

  def present_session_subscription_mode
    I18n.t(
      "activerecord.attributes.program.session_subscription_modes.#{session_subscription_mode}"
    )
  end

  def present_active_product
    if active_product
      humanized_money_with_symbol(active_product.price)
    else
      'NA'
    end
  end

  def self.available_languages
    Language.find(
      LanguagesProgram.pluck(:language_id).uniq
    )
  end

  def self.present_publication_status_select
    Program.publication_statuses.reject { |pub_status| pub_status == 'upcoming' }.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.program.publication_statuses.#{k}"
      end
    end
  end

  def self.present_session_subscription_modes_select
    Program.session_subscription_modes.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.program.session_subscription_modes.#{k}"
      end
    end
  end
end
