class CreateTextTranslations < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  def change
    create_table :mobility_text_translations do |t|
      t.string :locale, null: false
      t.string :key,    null: false
      t.text :value
      t.references :translatable, polymorphic: true, index: false
      t.timestamps null: false
    end
    add_index :mobility_text_translations, [:translatable_id, :translatable_type, :locale, :key], unique: true, name: :index_mobility_text_translations_on_keys
    add_index :mobility_text_translations, [:translatable_id, :translatable_type, :key], name: :index_mobility_text_translations_on_translatable_attribute
    # Account.find_each do |account|
    #   lang = account.shop.locale
    #  # editable fields
    #   account.editable_fields.each do |editable_field|
    #     sanitized = sanitize_sql_array(['insert into mobility_text_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, 'value', editable_field.read_attribute('value'), 'EditableField', editable_field.id])
    #     ActiveRecord::Base.connection.execute(sanitized)
    #   end
    #
    #   account.programs.each do |program|
    #    %w[goals description meta_description og_description].each do |attr|
    #      sanitized = sanitize_sql_array(['insert into mobility_text_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, program.read_attribute(attr), 'Program', program.id])
    #      ActiveRecord::Base.connection.execute(sanitized)
    #    end
    #   end
    #
    #   account.authors.each do |author|
    #     %w[bio].each do |attr|
    #       sanitized = sanitize_sql_array(['insert into mobility_text_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, author.read_attribute(attr), 'Author', author.id])
    #       ActiveRecord::Base.connection.execute(sanitized)
    #     end
    #   end
    # end
  end
end
