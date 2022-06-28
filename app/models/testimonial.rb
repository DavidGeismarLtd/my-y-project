class Testimonial < ApplicationRecord
  has_many :products, through: :products_testimonials
  acts_as_tenant(:account)
  belongs_to :account
  has_one_attached :image, dependent: :detach
end
