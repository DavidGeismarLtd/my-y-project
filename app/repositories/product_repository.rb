module ProductRepository
  include FriendlyId::ObjectUtils
  extend ActiveSupport::Concern

  included do
    scope :published_in_current_locale, lambda {
      i18n
        .publication_status_published
        .includes([
                    { image_cover_attachment: :blob },
                    { program: {
                      author: { avatar_attachment: :blob }
                    } },
                    { author: :string_translations },
                    { program_skills: :string_translations },
                    { group_skills: :string_translations },
                    :learning_item,
                    :image_cover_attachment,
                    :string_translations,
                    :languages_products,
                    :languages
                  ])
        .where.not(learning_item_type: 'Session')
    }

    scope :product_credit_count, lambda { |organization|
      Product
        .select('products.*, COUNT(DISTINCT organization_credits.id)')
        .with_paths_and_programs_with_future_end_date_sessions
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
      joins(
        "JOIN learning_items_skills
          ON products.learning_item_id = learning_items_skills.learning_item_id
         JOIN skills
          ON skills.id = learning_items_skills.skill_id
        "
      )
        .where('learning_items_skills.visible = (?)', true)
        .where('skills.slug IN (?)', slug)
    }

    scope :filter_by_skill_id, lambda { |skill_id|
      joins(
        "JOIN learning_items_skills
          ON products.learning_item_id = learning_items_skills.learning_item_id"
      )
        .where('learning_items_skills.skill_id = (?)', skill_id)
        .where('learning_items_skills.visible = (?)', true)
    }

    scope :filter_by_stripe_checkout_modes, lambda { |stripe_checkout_modes|
      where(
        stripe_checkout_mode: stripe_checkout_modes
      )
    }

    scope :filter_by_stripe_checkout_mode, lambda { |stripe_checkout_mode|
      where(stripe_checkout_mode: stripe_checkout_mode)
    }

    scope :filter_by_fundings, lambda { |fundings|
      where(
        funding: fundings
      )
    }

    scope :filter_by_funding, lambda { |funding|
      where(funding: funding)
    }

    scope :filter_by_skill_ids, lambda { |skill_ids|
      # limiting the number of filtering items
      skill_ids = skill_ids.first(10)
      joins(
        "JOIN learning_items_skills
          ON products.learning_item_id = learning_items_skills.learning_item_id"
      )
        .where('learning_items_skills.skill_id IN (?)', skill_ids)
        .where('learning_items_skills.visible = (?)', true)
    }

    scope :filter_by_skill_slugs, lambda { |slugs|
      # limiting the number of filtering items
      slugs = slugs.first(10)
      joins(
        "JOIN learning_items_skills
          ON products.learning_item_id = learning_items_skills.learning_item_id
         JOIN skills
          ON skills.id = learning_items_skills.skill_id
        "
      )
        .where('learning_items_skills.visible = (?)', true)
        .where('skills.slug IN (?)', slugs)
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
