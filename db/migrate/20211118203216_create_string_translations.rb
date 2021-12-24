class CreateStringTranslations < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  def change
    create_table :mobility_string_translations do |t|
      t.string :locale, null: false
      t.string :key, null: false
      t.string :value
      t.references :translatable, polymorphic: true, index: false
      t.timestamps null: false
    end
    add_index :mobility_string_translations, [:translatable_id, :translatable_type, :locale, :key], unique: true, name: :index_mobility_string_translations_on_keys
    add_index :mobility_string_translations, [:translatable_id, :translatable_type, :key], name: :index_mobility_string_translations_on_translatable_attribute
    add_index :mobility_string_translations, [:translatable_type, :key, :value, :locale], name: :index_mobility_string_translations_on_query_keys
    # Account.find_each do |account|
    #   lang = account.shop.locale
    #   account.programs.each do |program|
    #     %w[headline yunoo_title seo_title og_title].each do |attr|
    #       sanitized = sanitize_sql_array(['insert into mobility_string_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, program.read_attribute(attr), 'Program', program.id])
    #       ActiveRecord::Base.connection.execute(sanitized)
    #     end
    #     program.courses_programs.each do |course_program|
    #       %w[preview_video_url yunoo_title].each do |attr|
    #         sanitized = sanitize_sql_array(['insert into mobility_string_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, course_program.read_attribute(attr), 'CoursesProgram', course_program.id])
    #         ActiveRecord::Base.connection.execute(sanitized)
    #       end
    #     end
    #   end
    #   account.arguments.each do |argument|
    #     %w[description].each do |attr|
    #       sanitized = sanitize_sql_array(['insert into mobility_string_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, argument.read_attribute(attr), 'Argument', argument.id])
    #       ActiveRecord::Base.connection.execute(sanitized)
    #     end
    #   end
    #   account.authors.each do |author|
    #     %w[headline].each do |attr|
    #       sanitized = sanitize_sql_array(['insert into mobility_string_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, author.read_attribute(attr), 'Author', author.id])
    #       ActiveRecord::Base.connection.execute(sanitized)
    #     end
    #   end
    #   account.skills.each do |skill|
    #     %w[yunoo_name].each do |attr|
    #       sanitized = sanitize_sql_array(['insert into mobility_string_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, skill.read_attribute(attr), 'Skill', skill.id])
    #       ActiveRecord::Base.connection.execute(sanitized)
    #     end
    #   end
    # end
  end
end
