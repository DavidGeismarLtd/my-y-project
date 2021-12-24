class AddTranslatablePageToMobility < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  def change
    # Page.find_each do |page|
    #   %w[meta_description og_description].each do |attr_text|
    #     sanitized = sanitize_sql_array(['insert into mobility_text_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, page.account.global_config.default_locale, attr_text, page.read_attribute(attr_text), 'Page', page.id])
    #     ActiveRecord::Base.connection.execute(sanitized)
    #   end
    #   %w[og_title seo_title].each do |attr_str|
    #     sanitized = sanitize_sql_array(['insert into mobility_string_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now,  page.account.global_config.default_locale, attr_str, page.read_attribute(attr_str), 'Page', page.id])
    #     ActiveRecord::Base.connection.execute(sanitized)
    #   end
    # end
  end
end
