class Program < ApplicationRecord
  has_many :products, dependent: :nullify, as: :item
  has_many :program_goals, dependent: :destroy
  has_many :program_arguments, dependent: :destroy
  has_one_attached :image_cover
  belongs_to :author
  belongs_to :category
  validates :title, :headline, :description, :author, :category, :duration_in_hours, presence: true
  store_accessor :lms_data, :name, :elements
  scope :featured, -> { where(featured: true) }
  scope :not_published, -> { where(published: false)}
  scope :published, -> { where(published: true)}

  def price_in_cents
    # TODO, refacto this to a more robust query
    products&.last&.price_in_cents || 0
  end

  def price_in_euros
    price_in_cents / 100
  end
end
