# frozen_string_literal: true

# TODO: add logs
namespace :translations do
  desc 'migrate courses'
  task migrate_lms_translations: :environment do
    Product.first.text_translations
    # three sixty courses
    Mobility::Backends::ActiveRecord::KeyValue::TextTranslation
      .where(translatable_type: "Course")
      .update_all(translatable_type: "ThreeSixtyLearning::Course")
    Mobility::Backends::ActiveRecord::KeyValue::StringTranslation
      .where(translatable_type: "Course")
      .update_all(translatable_type: "ThreeSixtyLearning::Course")
    # three sixty programs
    Mobility::Backends::ActiveRecord::KeyValue::TextTranslation
      .where(translatable_type: "Program")
      .update_all(translatable_type: "ThreeSixtyLearning::Program")
    Mobility::Backends::ActiveRecord::KeyValue::StringTranslation
      .where(translatable_type: "Program")
      .update_all(translatable_type: "ThreeSixtyLearning::Program")
    # three sixty sessions
    Mobility::Backends::ActiveRecord::KeyValue::TextTranslation
      .where(translatable_type: "Session")
      .update_all(translatable_type: "ThreeSixtyLearning::Session")
    Mobility::Backends::ActiveRecord::KeyValue::StringTranslation
      .where(translatable_type: "Session")
      .update_all(translatable_type: "ThreeSixtyLearning::Session")
    
  end

  desc 'migrate slugs'
  task migrate_slugs: :environment do
    Account.find_each do |account|
      account.programs.each do |program|
        account.languages.each do |language|
          Mobility.with_locale language.code do
            program.save(validate: false)
          end
        end
      end
    end
  end
end
