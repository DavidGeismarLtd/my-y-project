class ProductsTestimonials < ApplicationRecord
  belongs_to :product
  belongs_to :testimonial
  acts_as_tenant(:account)
  belongs_to :account
end
