# lib/tasks/migrate_course_program.rake

namespace :course_program_pdf do
  # Description of the task for command line usage
  desc "Migrate course_program_pdf to localized versions"
  task migrate: :environment do
    # Iterates over each account in the database
    Account.find_each do |account|
      # Calls a method to handle the migration for each product of the account
      migrate_account_products(account)
    end
  end

  # Migrates products for a given account
  def migrate_account_products(account)
    # Iterates over each product of the account
    account.products.find_each do |product|
      # Calls a method to handle the migration for each language code
      migrate_product_languages(product, account.available_languages_codes)
    end
  end

  # Migrates the course_program_pdf for different language codes
  def migrate_product_languages(product, languages_codes)
    # Checks if the product has a course_program_pdf attached
    if product.course_program_pdf.attached?
      # Iterates over each language code
      languages_codes.each do |code|
        # Calls a method to copy the PDF to the localized field
        copy_pdf_to_localized_field(product, code)
      end
    end
  end

  # Copies the course_program_pdf to the localized field
  def copy_pdf_to_localized_field(product, language_code)
    # Constructs the name of the localized field
    localized_field = "course_program_pdf_#{language_code}"
    # Skips the process if the file is already migrated
    return if product.send(localized_field).attached?

    begin
      # Attaches the existing course_program_pdf blob to the new localized field
      product.send(localized_field).attach(product.course_program_pdf.blob)
      # Logs a success message
      puts "Migrated course_program_pdf for Product ##{product.id} to #{localized_field}"
    rescue => e
      # Logs an error message in case of failure
      puts "Failed to migrate Product ##{product.id}: #{e.message}"
    end
  end
end
