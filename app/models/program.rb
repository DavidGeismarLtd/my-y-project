class Program < ApplicationRecord
  default_scope { order(position: :asc, updated_at: :desc) }
  has_many :products, dependent: :nullify, as: :item
  has_many :program_arguments, dependent: :destroy
  has_many :program_pre_requisites, dependent: :destroy
  has_one_attached :image_cover
  belongs_to :author
  belongs_to :category
  validates :title, :headline, :description, :author, :category, :duration_in_hours, presence: true
  validates_length_of :title, maximum: 100
  validates_length_of :headline, maximum: 255
  store_accessor :lms_data, :name, :elements
  scope :featured, -> { where(featured: true) }
  scope :not_published, -> { where(published: false) }
  scope :published, -> { where(published: true) }

  delegate :price_in_euros, to: :active_product
  delegate :price_in_cents, to: :active_product
  delegate :dpc?, to: :category
  delegate :masterclass?, to: :category
  delegate :university_certification?, to: :category

  private

  def active_product
    products&.last || NullProduct.new
  end
end
