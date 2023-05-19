class AddSlugToAuthors < ActiveRecord::Migration[7.0]
  def change
    add_column :authors, :slug, :string
    add_index :authors, [:slug, :account_id], unique: true
    Author.find_each do |author|
      author.save(validate: false)
    end
  end
end
