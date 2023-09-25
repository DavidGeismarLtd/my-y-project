namespace :maglev do
  desc 'Create a Maglev site for an existing account'
  task :create_yunoo_site, %i[account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    if account.maglev_site.present?
      puts "🚨 This account has already a Maglev site"
      exit
    end

    require Rails.root.join('lib/maglev_legacy_site_importer').to_s

    ActiveRecord::Base.transaction do
      Maglev::Pro::GenerateSite.call(
        siteable: account,
        theme_id: 'classic',
        preset_id: 'import',
        name: "#{account.name}'s site",
        domain: account.full_domain,
        locales: account.languages.map do |language|
          Maglev::Site::Locale.new(label: language.name.capitalize, prefix: language.code)
        end.sort_by { |language| language.prefix == account.default_language_code ? 0 : 1 },
        interpolator_context: {
          account: account.slice(:name, :human_name, :email),
          legacy_pages: MaglevLegacySiteImporter::PagesDrop.new(account),
          legacy_app_style: MaglevLegacySiteImporter::StyleDrop.new(account),
          legacy_global_config: MaglevLegacySiteImporter::ConfigDrop.new(account),
          assets: ->(site) { MaglevLegacySiteImporter::Assets.new(account, site).upload! }
        }
      )
      raise 'Rollback!!!'
    end
  end
end
