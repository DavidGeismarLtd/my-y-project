class AddIdentifierToCategories < ActiveRecord::Migration[7.0]
  def up
    add_column :categories, :identifier, :string
    Category.reset_column_information

    Category.find_each do |category|
      identifier = category.slug.presence || category.lms_name.presence ||
                   category.name_fr.presence || category.name_en.presence || SecureRandom.hex(10)
      category.update_column(:identifier, identifier)  # `update_column` skips validations and callbacks
    end
  end

  def down
    remove_column :categories, :identifier
  end
end