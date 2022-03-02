class MigrateProgramPublicationStatuToProducts < ActiveRecord::Migration[6.1]
  def change
    # still dont understand why this is not working sometimes
    Program.where(publication_status: 'published').find_each do |program|
      product = program.active_product
      if product
        product.publication_status = 'published'
        product.save(validate: false)
      end
    end
  end
end
