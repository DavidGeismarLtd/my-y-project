Account.find_each do |account|
  SitemapGenerator::Sitemap.default_host = account.full_domain_with_protocol
  SitemapGenerator::Sitemap.sitemaps_path = "sitemaps/#{account.full_domain}"
  
  SitemapGenerator::Sitemap.create do
    if account.maglev_site.present?
      default_locale = account.default_language_code.to_s
      maglev_site = account.maglev_site
      maglev_services = ::Maglev.services(context: ::Maglev::ServiceContext.new)

      begin
        # Maglev pages
        account.maglev_site.pages.each do |page|
          add(
            maglev_services.get_page_fullpath.call(page: page, locale: maglev_site.default_locale_prefix), 
            lastmod: page.updated_at,
            priority: page.index? ? 1 : 0.5,
            alternate: maglev_site.locale_prefixes.map do |locale|
              next if locale == maglev_site.default_locale_prefix
              {
                href: maglev_services.get_page_fullpath.call(page: page, locale: locale),
                lang: locale
              }
            end.compact
          )
        end
      rescue Module::DelegationError => e
        Rails.logger.error "Error while generating sitemap for account #{account.id}: #{e.message}"
        Sentry.capture_exception(e)
      end

      # List of products
      # add(
      #   products_path(locale: default_locale),
      #   priority: 1, 
      #   changefreq: 'daily',
      #   alternate: account.available_languages.pluck(:code).map do |locale|
      #     next if locale == default_locale
      #     {
      #       href: products_path(locale: locale),
      #       lang: locale
      #     }
      #   end.compact
      # )

      # Each Product
      account.default_catalog.products.each do |product|
        next unless product.publication_status[default_locale]
        add(
          product_path(product, locale: default_locale), 
          lastmod: product.updated_at, 
          changefreq: 'daily', 
          priority: 1,
          alternate: account.available_languages.pluck(:code).map do |locale|
            next if locale == default_locale || !product.publication_status[locale]
            {
              href: product_path(product, locale: locale),
              lang: locale
            }
          end.compact
        )
      end

      # Each Skill
      account.skills.each do |skill|
        next if skill.products.published_in_all_given_locales([default_locale]).count.zero?
        add(
          skill_products_path(skill, locale: default_locale), 
          lastmod: skill.updated_at, 
          changefreq: 'daily', 
          priority: 1,
          alternate: account.available_languages.pluck(:code).map do |locale|
            next if locale == default_locale || skill.products.published_in_all_given_locales([locale]).count.zero?
            {
              href: skill_products_path(skill, locale: locale),
              lang: locale
            }
          end.compact
        )
      end
    else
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
      # adding paths prefixed with locale /fr, /it...
      if account.available_languages.count > 1
        account.available_languages.each do |language|
          add contact_path(locale: language.code), priority: 1, changefreq: 'weekly'
          # Add '/products'
          # add products_path(locale: language.code), priority: 1, changefreq: 'daily'

          # add /locale
          add root_path(locale: language.code), priority: 1, changefreq: 'daily'
          if account.default_catalog
            # Add all products:
            account.default_catalog.products.published_in_all_given_locales([language.code]).each do |product|
              add product_path(product, locale: language.code), lastmod: product.updated_at, changefreq: 'daily', priority: 1
            end
          end
          # Add all skills
          account.skills.visible_in_published_products(language.code).each do |skill|
            add skill_products_path(skill, locale: language.code), lastmod: skill.updated_at, changefreq: 'daily', priority: 1
          end
        end
      end

      # adding defaults paths not prefixed with locale
      Mobility.with_locale account.default_locale do
        add contact_path(locale: nil), priority: 1, changefreq: 'weekly'
        # # Add '/products'
        # add products_path(locale: nil), priority: 1, changefreq: 'daily'
        # Add /
        add root_path(locale: nil), priority: 1, changefreq: 'daily'

        # Add all products:
        account.default_catalog.products.published_in_all_given_locales([account.default_locale]).each do |product|
          add product_path(product, locale: nil), lastmod: product.updated_at, changefreq: 'daily', priority: 1
        end
        # Add all skills
        account.skills.visible_in_published_products.each do |skill|
          add skill_products_path(skill, locale: nil), lastmod: skill.updated_at, changefreq: 'daily', priority: 1
        end
      end
    end
  end
end