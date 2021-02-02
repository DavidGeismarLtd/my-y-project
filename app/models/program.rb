# frozen_string_literal: true

class Program < ApplicationRecord
  include Lms::Program
  default_scope { order(position: :asc, updated_at: :desc) }
  has_many :products, dependent: :nullify, as: :item
  has_many :sessions, dependent: :destroy
  belongs_to :group, optional: true
  has_and_belongs_to_many :arguments
  has_one_attached :image_cover
  belongs_to :author
  belongs_to :category, optional: true
  with_options(on: :published) do |published|
    published.validates :headline, :description, :category, :group, :duration_in_hours, presence: true
  end
  with_options(on: %i[published draft]) do |draft|
    draft.validates_length_of :title, maximum: 100
    draft.validates_length_of :headline, maximum: 255
  end
  with_options(on: %i[import draft published]) do |at_import|
    at_import.validates :title, :author, presence: true
  end
  store_accessor :lms_data, :name, :elements
  scope :with_future_sessions, lambda {
    joins(:sessions).where(
      '(sessions.lms_data::jsonb->> ?) > ?', 'startDate', Time.now
    )
  }
  scope :featured, lambda {
    published.with_product.with_future_sessions.where(featured: true)
  }
  scope :not_published, -> { where(published: false) }
  scope :published, -> { where(published: true) }
  scope :with_product, -> { joins(:products) }
  delegate :price_in_euros, to: :active_product
  delegate :price_in_cents, to: :active_product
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

  def last_future_session
    sessions
      .future
      .max_by(&:endDate)
  end
end
