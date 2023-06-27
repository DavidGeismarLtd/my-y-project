class AddSlugToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :slug, :string
    # add unique index on slug and account_id
    add_index :products, %i[slug account_id], unique: true
    
    Product.find_each do |product|
      product.skip_sync_stripe = true
      product.account.languages.each do |language|
        Mobility.with_locale(language.code) do
          if product.publication_status == 'published'
             current_localized_slug = Mobility::Backends::ActiveRecord::KeyValue::StringTranslation.find_by(locale: language.code.downcase, key: "slug", translatable_type: "Product", translatable_id: product.id)&.value
            if current_localized_slug.present?
              product.slug = current_localized_slug
              product.save(validate: false)
            end
          end
        end
      end
    end
    Product.where(slug: nil).find_each do |product|
      product.skip_sync_stripe = true
      Mobility.with_locale(product.account.default_language.code) do
        product.save(validate: false)
      end
    end
  end
end
