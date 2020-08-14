class Training < ApplicationRecord
  belongs_to :trainer
  belongs_to :category
  validates :title, :headline, :description, :price_in_cents, :trainer, :category, :duration_in_hours, presence: true
   scope :featured, -> { where(featured: true) }
end
