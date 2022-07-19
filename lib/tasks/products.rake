# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :products do
  desc 'update products on stripe'
  task regenerate_for_stripe: :environment do
    include StripeSupport
    Product.where.not(stripe_price_id: nil).find_each do |product|
      Stripe.api_key = stripe_platform_secret_key(product.account)
      Stripe::Price.update(
        product.stripe_price_id,
        {
          tax_behavior: 'inclusive'
        },
        { stripe_account: product.account.stripe_account['id'] }
      )
    end
  end
  desc 'headline as short description'
  task migrate_headline_as_short_description: :environment do
    Product.find_each do |product|
      product.short_description = product.headline
      product.save
    end
  end

  desc 'migrate publication_status to translatable_type'
  task migrate_publication_status_to_translatable_type: :environment do
    # include ActiveRecord::Sanitization::ClassMethods
    @published_counter = 0
    Product.find_each do |product|
      next unless product.account
      query="
        SELECT publication_status
        FROM products
        WHERE id = '#{product.id}'
      "
      results = ActiveRecord::Base.connection.execute(query)
      publication_status = results.first["publication_status"]
      product.account.available_languages_codes.each do |locale|
        Mobility.with_locale locale do
          product.skip_sync_stripe = true
          if product.account.available_languages_codes.count > 1
            # published && only_show_in_available_languages && current_locale included in available languages
            if product.only_show_in_available_languages
              if publication_status == 'published' && product.languages.pluck(:code).include?(locale.to_s)
                @published_counter += 1
                puts("publishing, product_id: #{product.id}, in #{locale}, total published #{@published_counter}")
                product.send("publication_status_#{locale}=", 'published')
              else
                product.send("publication_status_#{locale}=", 'draft')
              end
            else
              product.send("publication_status_#{locale}=", publication_status)
            end
          else
            product.send("publication_status_#{locale}=", publication_status)
          end
          product.save(validate: false)
        end
      end
    end
    puts("total published = #{@published_counter}")
  end
  # desc 'rename pub_status to publication_status'
  # task rename_pub_status_publication_status: :environment do
  #   Product.last.string_translations
  #    Mobility::Backends::ActiveRecord::KeyValue::StringTranslation.where(
  #     key: 'pub_status',
  #     translatable_type: 'Product'
  #   ).update_all(
  #     key: 'publication_status'
  #   )
  # end

  desc 'copy header_video to main_video - all locales'
  task migrate_header_video_into_main_video: :environment do
    locales = Language.pluck(:code)

    Product.all.each do |product|
      locales.each do |locale|
        att = "header_video_#{locale}".to_sym
        next unless product.respond_to?(att) && product.send(att).present?

        product.update "main_video_#{locale}".to_sym => product.send(att)
      end
    end
  end
end
