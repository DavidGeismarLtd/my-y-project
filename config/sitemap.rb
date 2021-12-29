Account.find_each do |account|
  SitemapGenerator::Sitemap.default_host = account.full_domain_with_protocol
  SitemapGenerator::Sitemap.sitemaps_path = "sitemaps/#{account.full_domain}"
  SitemapGenerator::Sitemap.create do

    # Put links creation logic here.
    #
    # The root path '/' and sitemap index file are added automatically for you.
    # Links are added to the Sitemap in the order they are specified.

    #
    # Usage: add(path, options={})
    #        (default options are used if you don't specify)
    #
    # Defaults: :priority => 0.5, :changefreq => 'weekly',
    #           :lastmod => Time.now, :host => default_host
    if account.available_languages.count > 1
      account.available_languages.each do |language|
        add contact_path(locale: language.code), priority: 1, changefreq: 'weekly'

        add terms_path(locale: language.code), priority: 1, changefreq: 'weekly'
        add privacy_policy_path(locale: language.code), priority: 1, changefreq: 'weekly'
        # Add '/programs'
        #
        add programs_path(locale: language.code), priority: 1, changefreq: 'daily'
        #
        # Add all programs:
        account.programs.publication_status_published.find_each do |program|
          add program_path(program, locale: language.code), lastmod: program.updated_at, changefreq: 'daily', priority: 1
        end
      end
    end
    add contact_path(locale: nil), priority: 1, changefreq: 'weekly'

    add terms_path(locale: nil), priority: 1, changefreq: 'weekly'
    add privacy_policy_path(locale: nil), priority: 1, changefreq: 'weekly'
    # Add '/programs'
    #
    add programs_path(locale: nil), priority: 1, changefreq: 'daily'
    #
    # Add all programs:
    account.programs.publication_status_published.find_each do |program|
      add program_path(program, locale: nil), lastmod: program.updated_at, changefreq: 'daily', priority: 1
    end
  end
end
