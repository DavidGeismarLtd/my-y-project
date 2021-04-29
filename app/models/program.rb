# frozen_string_literal: true

class Program < ApplicationRecord
  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'
  before_destroy :deprecate_products
  acts_as_tenant(:account)
  belongs_to :account
  include Lms::Program
  default_scope { order(position: :asc, updated_at: :desc) }
  has_many :products, as: :item
  has_many :tickets, dependent: :nullify
  has_many :sessions, dependent: :destroy
  has_many :registrations, through: :sessions
  belongs_to :program_recommandation, foreign_key: :program_recommandation_id, class_name: 'Program', optional: true
  enum publication_status: { published: 'published', upcoming: 'upcoming', draft: 'draft' }, _prefix: :publication_status
  enum session_subscription_mode: { auto: 'auto', selectable: 'selectable' }, _prefix: :session_subscription_mode
  validates :publication_status, inclusion: { in: publication_statuses.keys }
  belongs_to :group, optional: true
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
  scope :with_future_sessions, lambda {
    joins(:sessions).where(
      '(sessions.lms_data::jsonb->> ?) > ?', 'startDate', Time.now
    )
  }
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

  def open_for_registrations_session
    sessions
      .future
      .min_by(&:startDate)
  end

  def visible?
    %w[published upcoming].include?(publication_status) &&
      active_product.present? &&
      sessions.future.present?
  end

  def is_open_for_sale?
    active_product || has_future_sessions_open_for_sales?
  end

  def price_in_euros
    active_product&.price_in_euros || 'NA'
  end

  def price_in_cents
    active_product&.price_in_cents || 'NA'
  end

  def has_future_sessions_open_for_sales?
    sessions.future.joins(:products).present?
  end

  def last_future_session
    sessions
      .future
      .max_by(&:endDate)
  end

  def starting_price
    lowest_price_sessions.present? ? lowest_price_sessions : price_in_euros
  end

  def present_publication_status
    I18n.t("activerecord.attributes.program.publication_statuses.#{publication_status}")
  end

  def present_session_subscription_mode
    I18n.t("activerecord.attributes.program.session_subscription_modes.#{session_subscription_mode}")
  end

  def present_active_product
    if active_product
      "#{active_product.price_in_euros} €"
    else
      'NA €'
    end
  end

  def self.present_publication_status_select
    Program.publication_statuses.map { |k, v| [I18n.t("activerecord.attributes.program.publication_statuses.#{k}"), v] }
  end

  def self.present_session_subscription_modes_select
    Program.session_subscription_modes.map { |k, v| [I18n.t("activerecord.attributes.program.session_subscription_modes.#{k}"), v] }
  end

  def deprecate_products
    products.update_all(deprecated: true)
  end

  # remove free
  def lowest_price_sessions
    sessions.map do |session|
      session&.active_product&.price_in_euros
    end.compact.min
  end
end
