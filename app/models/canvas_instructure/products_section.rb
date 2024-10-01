# == Schema Information
#
# Table name: canvas_instructure_products_sections
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  product_id :bigint           not null
#  section_id :bigint           not null
#
# Indexes
#
#  index_canvas_instructure_products_sections_on_account_id  (account_id)
#  index_canvas_instructure_products_sections_on_product_id  (product_id)
#  index_products_sections_on_can_section_id                 (section_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (section_id => canvas_instructure_sections.id)
#
module CanvasInstructure
  class ProductsSection < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :section, class_name: 'CanvasInstructure::Section'

    def self.table_name_prefix
      'canvas_instructure_'
    end
  end
end
