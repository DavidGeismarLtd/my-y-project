class CreateCatalogs < ActiveRecord::Migration[7.0]
  def change
    create_table :catalogs do |t|
      t.string :name
      t.string :slug
      t.text :description
      t.references :account, null: false, foreign_key: true
      # t.references :organization, foreign_key: true
      t.boolean :active_checkout_types_filter, default: true
      t.boolean :active_fundings_filter, default: false
      t.boolean :active_languages_filter, default: true
      t.boolean :active_skills_filter, default: true
      # t.boolean :public, default: true
      t.boolean :is_default, default: false, null: false
      t.index %i[slug account_id], unique: true
      t.timestamps
    end

    add_index :catalogs, [:account_id, :is_default], unique: true, where: "is_default = true"


    create_table :catalogs_products do |t|
      t.belongs_to :catalog, index: true
      t.belongs_to :product, index: true
      t.belongs_to :account, index: true
    end

    Account.find_each do |account|
      catalog = account.catalogs.create!(
        name: 'Default Public Catalog',
        description: 'This is the default public catalog.',
        active_checkout_types_filter: true,
        active_fundings_filter: false,
        active_languages_filter: true,
        active_skills_filter: true,
        is_default: true
      )
    
      account.products.find_each do |product|
        CatalogsProduct.create!(catalog: catalog, product: product, account: account)
      end
    end
  end
end
