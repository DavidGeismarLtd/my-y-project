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
    # adding paths prefixed with locale /fr, /it...
    if account.available_languages.count > 1
      account.available_languages.each do |language|
        add contact_path(locale: language.code), priority: 1, changefreq: 'weekly'
        # Add '/products'
        add products_path(locale: language.code), priority: 1, changefreq: 'daily'

        # add /locale
        add root_path(locale: language.code), priority: 1, changefreq: 'daily'
        # Add all products:
        account.products.published_in_all_given_locales([language.code]).each do |product|
          add product_path(product, locale: language.code), lastmod: product.updated_at, changefreq: 'daily', priority: 1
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
      # Add '/products'
      add products_path(locale: nil), priority: 1, changefreq: 'daily'
      # Add /
      add root_path(locale: nil), priority: 1, changefreq: 'daily'

      # Add all products:
      account.products.published_in_all_given_locales([account.default_locale]).each do |product|
        add product_path(product, locale: nil), lastmod: product.updated_at, changefreq: 'daily', priority: 1
      end
      # Add all skills
      account.skills.visible_in_published_products.each do |skill|
        add skill_products_path(skill, locale: nil), lastmod: skill.updated_at, changefreq: 'daily', priority: 1
      end
    end
  end
end
