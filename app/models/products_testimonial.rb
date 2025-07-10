# == Schema Information
#
# Table name: products_testimonials
#
#  id             :bigint           not null, primary key
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  account_id     :bigint           not null
#  product_id     :bigint           not null
#  testimonial_id :bigint           not null
#
# Indexes
#
#  index_products_testimonials_on_account_id      (account_id)
#  index_products_testimonials_on_product_id      (product_id)
#  index_products_testimonials_on_testimonial_id  (testimonial_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (testimonial_id => testimonials.id)
#
class ProductsTestimonial < ApplicationRecord
  include Tenantable
  belongs_to :product
  belongs_to :testimonial

  before_save do
    self.account_id = product.account_id if account_id.nil?
  end
end
