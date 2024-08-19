# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :products do
  desc 'headline as short description'
  task migrate_headline_as_short_description: :environment do
    Product.find_each do |product|
      product.short_description = product.headline
      product.save
    end
  end


  desc 'Products published in test mode'
  task alert_products_published_in_test_mode: :environment do
    # except demos
    Account.find_each do |account|
      next if account.demo?
      problematic_products = account.products.where(is_published: true, stripe_payment_mode: "test", acquisition_mode: ["payment", "subscription"])
      if problematic_products.present?
        ProductsMailer.with(products: problematic_products, account: account).alert_products_published_in_test_mode.deliver_now
      end
    end
  end

  task alert_products_with_archived_related_lms_objects: :environment do
    Account.find_each do |account|
      next if account.demo?
      possible_problematic_products = account.products.where(is_published: true)
      real_problematic_products = []
      possible_problematic_products.each do |product|
        archived_learning_item = nil
        archived_groups = []
        if product.learning_item&.archived?
          archived_learning_item = product.learning_item
        end

        case account.lms_type
        when 'three_sixty_learning'
          product.three_sixty_learning_groups.each do |group|
            archived_groups << group if group.archived?
          end
        when 'rise_up'
          product.rise_up_groups.each do |group|
            archived_groups << group if group.archived?
          end
        when 'moodle'
          product.moodle_groups.each do |group|
            archived_groups << group if group.archived?
          end
        end


        
        # we should also do it for archived sessions and session groups...

        if archived_learning_item || archived_groups.present?
          real_problematic_products << {
            product: product,
            archived_learning_item: archived_learning_item,
            archived_groups: archived_groups
          }
          ProductsMailer.with(products: real_problematic_products, account: account.alert_products_with_archived_related_lms_objects.deliver_now
        end
      end
    end


  desc 'update learning_items'
  task update_learning_items: :environment do
    Product.find_each do |product|
      product.skip_sync_stripe = true
      if product.learning_item_type
        product.learning_item_type = "ThreeSixtyLearning::#{product.learning_item_type}"
        product.save(validate: false)
      end
    end
    LearningItemsSkill.find_each do |learning_item_skill|
      if learning_item_skill.learning_item_type.present?
        learning_item_skill.learning_item_type = "ThreeSixtyLearning::#{learning_item_skill.learning_item_type}"
        learning_item_skill.save(validate: false)
      end
    end
  end

  desc 'remove all blank divs from text in product descriptions and details'
  task clean_up_rich_text: :environment do
    # trick to load the class translations
    Product.first.text_translations
    Mobility::Backends::ActiveRecord::KeyValue::TextTranslation.where(
      key: ["description", "bio", "goals", "prerequisites"]
    ).each do |translation|
      if translation.translatable
        translation.value = translation.value&.gsub(/<div>\s*(<br>\s*)*<\/div>\z|<div>\s*<\/div>\z/, "")
        translation.save!
      else
        translation.destroy
      end
    end
  end


  desc 'migrate product sessions_selection_mode'
  task migrate_sessions_selection: :environment do
    Product.find_each do |product|
      product.skip_sync_stripe = true
      if product.learning_item_type == 'Program' && product.learning_item
        product.sessions_selection_mode = if product.learning_item.session_subscription_mode == 'selectable'
          'display_sessions_with_future_end_date'
        else
          'automatic_earliest_start_date_with_future_end_date'
        end
        product.save(validate: false)
      end
    end
  end

  desc 'switch products to display price_ttc' do
    task switch_products_to_display_price_with_tax: :environment do
      Product.find_each do |product|
        product.display_price_kind = 'price_with_tax'
        product.skip_sync_stripe = true
        product.save(validate: false)
      end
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

  desc 'migrate products to live mode'
  task migrate_stripe_payment_mode_to_live: :environment do
    Account.stripe_payment_mode_live.find_each do |account_live|
      account_live.products.each do |product|
        product.skip_sync_stripe = true
        product.stripe_payment_mode = 'live'
        product.save(validate: false)
      end
    end
  end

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
