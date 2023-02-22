module ProductRepository
  include FriendlyId::ObjectUtils
  include ::PgSearch::Model
  extend ActiveSupport::Concern

  included do
    scope :published_in_current_locale, lambda {
      i18n
        .publication_status_published
        .where.not(learning_item_type: 'Session')
    }

    # Product.search_in_all_string_translations
    # pg_search_scope :search_in_all_string_translations,
    #                 associated_against: {
    #                   string_translations: [:value]
    #                 },
    #                 using: {
    #                   tsearch: { prefix: true }
    #                 }

    # TODO: we need to use uniq after this scope to filter out duplicates
    # couldnt figure out how to include DISTNCT in this scope
    # it always throws an error SELECT DISTINCT, ORDER BY expressions must appear in select list
    # https://chat.openai.com/chat/98c48d77-0422-450f-865e-1a8c65ce7787
    scope :search_by_yunoo_title_or_short_description, lambda { |query|
      # TODO: reactivate this produces memory errors
      # need to investigate why ????
      # limit(10)
      # joins(:string_translations)
      #   .where(
      #     string_translations: {
      #       key: %w[yunoo_title short_description],
      #       locale:
      #     }
      #   )
      ransack(yunoo_title_or_short_description_i_cont: query).result
    }

    scope :product_credit_count, lambda { |organization|
      Product
        .select('products.*, COUNT(DISTINCT organization_credits.id)')
        .with_paths_or_programs_with_future_end_date_sessions
        .joins("LEFT OUTER JOIN organization_credits ON organization_credits.product_id = products.id AND organization_credits.organization_id = #{organization.id} AND organization_credits.status = 'valid'")
        .published_in_current_locale
        .group(:'products.id')
        .map do |p|
        p.valid_credits_count = p.count
        p
      end
    }

    scope :product_credit_count_moodle, lambda { |organization|
      Product
        .select('products.*, COUNT(DISTINCT organization_credits.id)')
        .joins(:moodle_course)
        .joins("LEFT OUTER JOIN organization_credits ON organization_credits.product_id = products.id AND organization_credits.organization_id = #{organization.id} AND organization_credits.status = 'valid'")
        .published_in_current_locale
        .group(:'products.id')
        .map do |p|
        p.valid_credits_count = p.count
        p
      end
    }

    scope :filter_by_skill_slugs_or_ids, lambda { |slug_or_ids|
      if slug_or_ids.first.friendly_id?
        filter_by_skill_slugs(slug_or_ids)
      else
        filter_by_skill_ids(slug_or_ids)
      end
    }
    scope :filter_by_skill_slug, lambda { |slug|
      joins(:skills)
        .where('skills.slug IN (?)', slug)
    }

    scope :filter_by_skill_id, lambda { |skill_id|
      joins(:skills)
        .where(skills: { id: skill_id })
    }

    scope :filter_by_stripe_checkout_modes, lambda { |stripe_checkout_modes|
      where(
        stripe_checkout_mode: stripe_checkout_modes
      )
    }

    scope :filter_by_stripe_checkout_mode, lambda { |stripe_checkout_mode|
      where(stripe_checkout_mode:)
    }

    scope :filter_by_fundings, lambda { |fundings|
      where(
        funding: fundings
      )
    }

    scope :filter_by_funding, lambda { |funding|
      where(funding:)
    }

    scope :filter_by_skill_ids, lambda { |skill_ids|
      # limiting the number of filtering items
      skill_ids = skill_ids.first(10)
      joins(:skills)
        .where('skills.id IN (?)', skill_ids)
    }

    scope :filter_by_skill_slugs, lambda { |slugs|
      # limiting the number of filtering items
      slugs = slugs.first(10)
      joins(:skills)
        .where('skills.slug IN (?)', slugs)
    }

    scope :filter_by_category_slug, lambda { |category_slug|
      joins(categories_products: :category)
        .where('categories.slug IN (?)', category_slug)
    }

    scope :filter_by_category_slugs, lambda { |category_slugs|
      slugs = category_slugs.first(10)
      joins(categories_products: :category)
        .where('categories.slug IN (?)', slugs)
    }

    scope :filter_by_language_slugs, lambda { |language_slugs|
      # limiting the number of filtering items
      language_slugs = language_slugs.first(10)
      joins(languages_products: :language)
        .where('languages.slug IN (?)', language_slugs)
    }

    scope :filter_by_language_slug, lambda { |language_slug|
      joins(languages_products: :language)
        .where('languages.slug IN (?)', language_slug)
    }

    scope :filter_by_language_id, lambda { |language_id|
      includes(:languages_products)
        .where('languages_products.language_id': language_id)
    }

    scope :filter_by_language_ids, lambda { |language_ids|
      # limiting the number of filtering items
      language_ids = language_ids.first(10)
      includes(:languages_products)
        .where('languages_products.language_id IN (?)', language_ids)
    }
  end
end
