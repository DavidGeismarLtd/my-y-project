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
