class MigrateProgramPublicationStatuToProducts < ActiveRecord::Migration[6.1]
  def change
    # still dont understand why this is not working sometime
    # Program.where(publication_status: 'published').find_each do |program|
    #   product = Product.find_by(
    #     learning_item_type: 'Program',
    #     learning_item_id: program.id,
    #     deprecated: false
    #   )
    #   product.update_column(
    #     'publication_status', 'published'
    #   ) if product
    # end
  end
end

# To test
# should be almost the same minus program that didnt have any product associated
# Program.where(publication_status: 'published').count == Product.where(publication_status: 'published').count
