namespace :maglev do
  desc 'Create a Maglev site for an existing account'
  task :delete_site, %i[account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    if account.maglev_site.blank?
      puts "🚨 This account doesn't have a Maglev site"
      exit
    end
    account.maglev_site.destroy
  end

  # bundle exec rake maglev:create_yunoo_site\["Demo"\]
  task :create_yunoo_site, %i[account_name theme_id preset_id] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    if account.maglev_site.present?
      puts "🚨 This account has already a Maglev site"
      exit
    end

    require Rails.root.join('lib/maglev_legacy_site_importer').to_s
    theme = args[:theme_id].presence || 'classic'
    preset = args[:preset_id].presence || 'import'
    ActiveRecord::Base.transaction do
      # 1. Generate the Maglev site
      Maglev::Pro::GenerateSite.call(
        siteable: account,
        theme_id: theme,
        preset_id: preset,
        name: "#{account.name}'s site",
        domain: account.full_domain,
        locales: account.languages.map do |language|
          Maglev::Site::Locale.new(label: language.name.capitalize, prefix: language.code)
        end.sort_by { |language| language.prefix == account.default_language_code ? 0 : 1 },
        interpolator_context: {
          # usable in liquid code
          account: account.slice(:name, :human_name, :email),
          legacy_pages: MaglevLegacySiteImporter::PagesDrop.new(account),
          legacy_app_style: MaglevLegacySiteImporter::StyleDrop.new(account),
          legacy_global_config: MaglevLegacySiteImporter::ConfigDrop.new(account),
          assets: ->(site) { MaglevLegacySiteImporter::Assets.new(account, site).upload! }
        }
      )

      # 2. Copy the favicon
      if account.app_style.app_favicon.attached?
        config = account.global_config
        config.favicon.attach account.app_style.app_favicon.blob
        config.save!
      end
    end

    puts "🎉 Maglev site created!"
  end

  # desc "Delete specified sections from every page of a Maglev site for a given account"
  # task delete_sections: :environment do
  #   # ENV parameters: ACCOUNT_NAME (String), SECTIONS (comma-separated)
  #   account_name = ENV['ACCOUNT_NAME']
  #   sections_to_delete = ENV['SECTIONS']&.split(',') || []

  #   unless account_name && sections_to_delete.any?
  #     puts "Usage: rake maglev:delete_sections ACCOUNT_NAME=... SECTIONS=section1,section2"
  #     exit 1
  #   end

  #   account = Account.find_by(name: account_name)
  #   unless account && account.maglev_site
  #     puts "Account or Maglev site not found for '#{account_name}'"
  #     exit 1
  #   end

  #   account.maglev_site.pages.find_each do |page|
  #     original = page.sections_translations.deep_dup
  #     cleaned = original.transform_values do |sections|
  #       Array(sections).reject { |sec| sections_to_delete.include?(sec['type']) }
  #     end

  #     page.update_columns(sections_translations: cleaned)
  #     puts "Cleaned page id=#{page.id}: removed #{sections_to_delete.join(', ')}"
  #   end

  #   puts "Done deleting sections: #{sections_to_delete.join(', ')} for account: #{account_name}"
  # end
end
