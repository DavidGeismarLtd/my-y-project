module Seed
  class FetchProductDataService < ApplicationService
    attr_accessor :lms_type, :data_folder, :product_index

    def initialize(lms_type: 'rise_up', data_folder: 'demo_data', product_index: 0)
      self.lms_type = lms_type
      self.data_folder = data_folder
      self.product_index = product_index
    end

    def call
      products_data[product_index]
    end

    private

    def base_file_path
      @base_file_parth ||= Rails.root.join('app', data_folder, 'base_products.yml')
    end

    def lms_type_file_path
      @lms_type_file_path ||= Rails.root.join('app', data_folder, "#{lms_type}_products.yml")
    end

    def base_data
      @base_data ||= YAML.load_file(base_file_path)
    end

    def lms_specific_data
      @lms_specific_data ||= File.exist?(lms_type_file_path) ? YAML.load_file(lms_type_file_path) : []
    end

    def products_data
      # Merge the base data with the account-specific data
      @products_data ||= base_data.map.with_index do |base_product, index|
        if lms_specific_data
          product_lms_specific_data = lms_specific_data[index] || {}
          base_product.merge(product_lms_specific_data)
        else
          base_product
        end
      end
    end
  end
end
