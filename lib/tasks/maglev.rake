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

  desc "Delete specified sections from every page and site-scoped sections for a Maglev site of a given account"
  task delete_sections: :environment do
    # ENV parameters: ACCOUNT_NAME (String), SECTIONS (comma-separated)
    account_name = ENV['ACCOUNT_NAME']
    sections_to_delete = ENV['SECTIONS']&.split(',') || []

    unless account_name && sections_to_delete.any?
      puts "Usage: rake maglev:delete_sections ACCOUNT_NAME=riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise SECTIONS=navbar_simple"
      exit 1
    end

    account = Account.find_by(name: account_name)
    site    = account&.maglev_site
    unless site
      puts "Account or Maglev site not found for '#{account_name}'"
      exit 1
    end

    # Remove site-scoped instances if present
    site_trans = site.sections_translations.deep_dup
    modified_site = false
    new_site_trans = site_trans.transform_values do |sections|
      filtered = Array(sections).reject { |sec| sections_to_delete.include?(sec['type']) }
      modified_site ||= (filtered.size != sections.size)
      filtered
    end
    if modified_site
      site.update_columns(sections_translations: new_site_trans)
      puts "Site-level: removed sections #{sections_to_delete.join(', ')}"
    end

    site.pages.find_each do |page|
      original = page.sections_translations.deep_dup
      cleaned = original.transform_values do |sections|
        Array(sections).reject { |sec| sections_to_delete.include?(sec['type']) }
      end

      page.update_columns(sections_translations: cleaned)
      puts "Cleaned page id=#{page.id}: removed #{sections_to_delete.join(', ')}"
    end

    puts "Done deleting sections: #{sections_to_delete.join(', ')} for account: #{account_name}"
  end


  desc "Reset a section's settings and blocks to its YML defaults for every page and site-scoped section of a Maglev site for a given account"
  task reset_sections: :environment do
    account_name = ENV['ACCOUNT_NAME']
    section_type = ENV['SECTION']

    unless account_name && section_type
      puts "Usage: rake maglev:reset_sections ACCOUNT_NAME=... SECTION=section_type"
      exit 1
    end

    account = Account.find_by(name: account_name)
    site    = account&.maglev_site
    unless site
      puts "Account or Maglev site not found for '#{account_name}'"
      exit 1
    end

    theme_id = account.maglev_site.theme_id
    theme_dir = Rails.root.join('app', 'themes', theme_id)
    yaml_files = Dir[File.join(theme_dir, '**', "#{section_type}.yml")]

    if yaml_files.empty?
      puts "Section definition not found for '#{section_type}' under #{theme_dir}"
      exit 1
    end
    yaml_path = yaml_files.first
    definition = YAML.load_file(yaml_path)

    # Extract default settings from the section definition
    default_settings = (definition['settings'] || []).map { |f| { 'id' => f['id'], 'value' => f['default'] } }

    # Reset site-scoped section if present
    site_trans = site.sections_translations.deep_dup
    site_modified = false
    new_site_trans = site_trans.transform_values do |sections|
      Array(sections).map do |sec|
        if sec['type'] == section_type
          site_modified = true
          sec.merge('settings' => default_settings.deep_dup, 'blocks' => [])
        else
          sec
        end
      end
    end
    if site_modified
      site.update_columns(sections_translations: new_site_trans)
      puts "Site-level: reset section '#{section_type}' settings and blocks"
    end

    site.pages.find_each do |page|
      page_trans   = page.sections_translations.deep_dup
      page_modified = false
      new_page_trans = page_trans.transform_values do |sections|
        Array(sections).map do |sec|
          if sec['type'] == section_type
            page_modified = true
            sec.merge('settings' => default_settings.deep_dup, 'blocks' => [])
          else
            sec
          end
        end
      end
      if page_modified
        page.update_columns(sections_translations: new_page_trans)
        puts "Page #{page.id}: reset section '#{section_type}' settings and blocks"
      end
    end

    puts "Done resetting settings for section '#{section_type}' to YML defaults for account: #{account_name}"  
  end
end
