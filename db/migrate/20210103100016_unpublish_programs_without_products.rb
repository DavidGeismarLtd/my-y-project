# unpublishes programs that dont have an active product set
class UnpublishProgramsWithoutProducts < ActiveRecord::Migration[6.0]
  def change
    Program.published.each do |program|
      if program.active_product.is_a? NullProduct
        program.published = false
        program.save
      end
    end
  end
end
