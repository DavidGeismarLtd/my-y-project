class AddGlobalConfigTranslatablesToMobilityTables < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  def change
    GlobalConfig.find_each do |gc|
      %w[program_index_meta_description program_index_og_description].each do |attr_text|
        sanitized = sanitize_sql_array(['insert into mobility_text_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, gc.default_locale, attr_text, gc.read_attribute(attr_text), 'GlobalConfig', gc.id])
        ActiveRecord::Base.connection.execute(sanitized)
      end
      %w[program_index_og_title program_index_seo_title].each do |attr_str|
        sanitized = sanitize_sql_array(['insert into mobility_string_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now,  gc.default_locale, attr_str, gc.read_attribute(attr_str), 'GlobalConfig', gc.id])
        ActiveRecord::Base.connection.execute(sanitized)
      end
    end
  end
end
