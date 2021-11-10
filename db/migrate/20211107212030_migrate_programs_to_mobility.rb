class MigrateProgramsToMobility < ActiveRecord::Migration[6.0]
  include ActiveRecord::Sanitization::ClassMethods
  def change
    Account.find_each do |account|
      lang = account.shops.first.locale
      account.programs.each do |program|
        %w[yunoo_title headline description goals].each do |attr|
          sanitized = sanitize_sql_array(['insert into mobility_text_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, program.read_attribute(attr), 'Program', program.id])
          ActiveRecord::Base.connection.execute(sanitized)
        end
      end
      account.arguments.each do |argument|
        %w[description].each do |attr|
          sanitized = sanitize_sql_array(['insert into mobility_text_translations (created_at, updated_at, locale, key, value, translatable_type, translatable_id) values (?, ?, ?, ?, ?, ?, ?)', Time.now, Time.now, lang, attr, argument.read_attribute(attr), 'Argument', argument.id])
          ActiveRecord::Base.connection.execute(sanitized)
        end
      end
    end
  end
end
