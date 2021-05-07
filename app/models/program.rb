# frozen_string_literal: true

class Program < ApplicationRecord
  include MoneyRails::ActionViewExtension

  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'
  acts_as_tenant(:account)
  belongs_to :account
  include Lms::Program
  default_scope { order(position: :asc, updated_at: :desc) }
  has_many :products, as: :item, dependent: :destroy
  has_many :tickets, dependent: :nullify
  has_many :sessions, dependent: :destroy
  has_many :registrations, through: :sessions
  belongs_to :program_recommandation, foreign_key: :program_recommandation_id, class_name: 'Program', optional: true
  enum publication_status: { published: 'published', upcoming: 'upcoming', draft: 'draft' }, _prefix: :publication_status
  enum session_subscription_mode: { sliding: 'sliding', unique: 'unique', selectable: 'selectable' }, _prefix: :session_subscription_mode
  validates :publication_status, inclusion: { in: publication_statuses.keys }
  has_and_belongs_to_many :arguments
  has_one_attached :image_cover
  belongs_to :author
  belongs_to :category, optional: true
  with_options(on: %i[published upcoming]) do |published|
    published.validates :headline, :description, :duration_in_hours, presence: true
  end
  with_options(on: %i[published draft upcoming]) do |draft|
    draft.validates_length_of :title, maximum: 100
    draft.validates_length_of :headline, maximum: 255
  end
  with_options(on: %i[import draft published upcoming]) do |at_import|
    at_import.validates :title, :author, presence: true
  end
  store_accessor :lms_data, :name, :elements
  scope :featured, lambda {
    visible.where(featured: true)
  }
  scope :visible, -> { where(publication_status: %w[published upcoming]) }
  scope :with_product, -> { joins(:products) }
  delegate :dpc?, to: :category
  delegate :masterclass?, to: :category
  delegate :university_certification?, to: :category

  def active_product
    products&.last
  end

  def open_for_registrations_sessions
    case session_subscription_mode
    when :sliding
      sessions
        .future_start_date
        .min_by(&:startDate)
    when :unique
      sessions
        .future_end_date
        .min_by(&:start_date)
    when :selectable
    end
  end

  def is_open_for_sale?
    active_product && has_future_sessions_open_for_sales?
  end

  def is_upcoming_tag?
    publication_status_upcoming? || !open_for_registrations_session
  end

  def price
    active_product&.price || 'NA'
  end

  def price_cents
    active_product&.price_cents || 'NA'
  end

  def has_future_sessions_open_for_sales?
    case session_subscription_mode
    when :sliding
      sessions.future_start_date.joins(:products).present?
    when :unique, :selectable
      sessions.future_end_date.joins(:products).present?
    end
  end

  def has_selectable_saleable_sessions?
    session_subscription_mode_selectable? && has_future_sessions_open_for_sales?
  end

  def starting_price
    lowest_price_sessions.present? ? lowest_price_sessions : price
  end

  def present_publication_status
    I18n.t("activerecord.attributes.program.publication_statuses.#{publication_status}")
  end

  def present_session_subscription_mode
    I18n.t("activerecord.attributes.program.session_subscription_modes.#{session_subscription_mode}")
  end

  def present_active_product
    if active_product
      humanized_money_with_symbol(active_product.price)
    else
      'NA'
    end
  end

  def self.present_publication_status_select
    Program.publication_statuses.map { |k, v| [I18n.t("activerecord.attributes.program.publication_statuses.#{k}"), v] }
  end

  def self.present_session_subscription_modes_select
    Program.session_subscription_modes.map { |k, v| [I18n.t("activerecord.attributes.program.session_subscription_modes.#{k}"), v] }
  end

  # remove free
  def lowest_price_sessions
    sessions.map do |session|
      session&.active_product&.price
    end.compact.min
  end
end
