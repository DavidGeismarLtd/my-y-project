class MigrateProgramPublicationStatuToProducts < ActiveRecord::Migration[6.1]
  def change
    # still dont understand why this is not working sometime
    Program.where(publication_status: 'published').find_each do |program|
      product = Product.find_by(
        learning_item_type: 'Program',
        learning_item_id: program.id,
        deprecated: false
      )
      if product
        product.update_column(
          'publication_status', 'published'
        )
      end
    end
  end
end
