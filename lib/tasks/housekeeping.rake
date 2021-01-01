# frozen_string_literal: true

namespace :housekeeping do
  desc 'Unpublished programs without an active product'
  task unpublish_programs_without_product: :environment do
    Program.published.each do |program|
      if program.active_product.is_a? NullProduct
        program.published = false
        program.save
      end
    end
  end
end
