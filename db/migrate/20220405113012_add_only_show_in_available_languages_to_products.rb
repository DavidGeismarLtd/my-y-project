class AddOnlyShowInAvailableLanguagesToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :only_show_in_available_languages, :boolean, default: false
    Program.find_each do |program|
      product = Product.find_by(
        learning_item_type: 'Product',
        learning_item_id: program.id,
        deprecated: false
      )
      if product && program.only_show_in_available_languages
        product.update(only_show_in_available_languages: program.only_show_in_available_languages)
      end
    end
  end
end
