class MigrateProgramImageCoverToProducts < ActiveRecord::Migration[6.1]
  def up
    # ActiveStorage::Attachment.where(record_type: 'Program').each do |active_storage_attachment|
    #   program = Program.find(active_storage_attachment.record_id)
    #   product = Product.find_by(
    #     learning_item_type: 'Program',
    #     learning_item_id: program.id,
    #     deprecated: false
    #   )
    #   if product
    #     active_storage_attachment.update(
    #       record_type: 'Product',
    #       record_id: product.id
    #     )
    #   end
    # end
  end

  # TO CHECK BEFORE MIGRATION
  # ActiveStorage::Attachment.where(record_type: 'Program').count
  # should be equal to ActiveStorage::Attachment.where(record_type: 'Product').count after

  def down
    # ActiveStorage::Attachment.where(record_type: 'Product').each do |active_storage_attachment|
    #   product = Product.find(active_storage_attachment.record_id)
    #   if product
    #     active_storage_attachment.update(
    #       record_type: 'Program',
    #       record_id: product.three_sixty_learning_program.id
    #     )
    #   end
    # end
  end
end

# ActiveStorage::Attachment.where(record_type: 'Product').count
