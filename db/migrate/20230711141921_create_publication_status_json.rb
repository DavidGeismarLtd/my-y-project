class CreatePublicationStatusJson < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :publication_status, :jsonb

    Product.find_each do |product|
      publication_statuses = {}
      Mobility::Backends::ActiveRecord::KeyValue::StringTranslation.where(translatable_type: 'Product', translatable_id: product.id, key: 'publication_status').pluck(:locale, :value).each do |locale, value|
        publication_statuses[locale] = value == "published"
      end
      product.update_column(:publication_status, publication_statuses)  
    end
  end
end
