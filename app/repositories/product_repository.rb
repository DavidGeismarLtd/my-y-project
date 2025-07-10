module ProductRepository
  include FriendlyId::ObjectUtils
  include ::PgSearch::Model
  extend ActiveSupport::Concern

  included do
    scope :published_in_current_locale, lambda {
      where('products.publication_status ->> ? = ?', I18n.locale, 'true')
    }

    scope :search_by_yunoo_title_or_short_description, lambda { |query|
      ransack(yunoo_title_or_short_description_i_cont: query).result
    }

    scope :organization_products_published_in_current_locale, lambda { |account|
      case account.lms_type
      when 'three_sixty_learning'
        ::Product.three_sixty_learning_organization_products_published_in_current_locale
      when 'moodle'
        ::Product.moodle_organization_products_published_in_current_locale
      when 'rise_up'
        ::Product.rise_up_organization_products_published_in_current_locale
      when 'moodle'
        ::Product.moodle_organization_products_published_in_current_locale
      when 'canvas_instructure'
        ::Product.canvas_instructure_organization_products_published_in_current_locale
        # INSERT_ADDITIONAL_LMS_CASE_FOR_organization_products_published_in_current_locale
      end
    }

    scope :product_credit_count, lambda { |organization|
      case organization.account.lms_type
      when 'three_sixty_learning'
        three_sixty_learning_product_credit_count(organization)
      when 'moodle'
        moodle_product_credit_count(organization)
      when 'rise_up'
        rise_up_product_credit_count(organization)
      when 'moodle'
        moodle_product_credit_count(organization)
      when 'canvas_instructure'
        canvas_instructure_product_credit_count(organization)
        # INSERT_ADDITIONAL_LMS_CASE_FOR_product_credit_count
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

    scope :filter_by_acquisition_modes, lambda { |acquisition_modes|
      where(
        acquisition_mode: acquisition_modes
      )
    }

    scope :filter_by_acquisition_mode, lambda { |acquisition_mode|
      where(acquisition_mode:)
    }

    scope :filter_by_fundings, lambda { |fundings|
      where(
        funding: fundings
      )
    }

    scope :filter_by_funding, lambda { |funding|
      where(funding:)
    }

    scope :filter_by_duration_range, lambda { |duration_range|
      # Convert the array elements from strings to integers
      min, max = duration_range.map(&:to_i)
      where(duration_in_minutes: min..max)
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

    scope :filter_by_entity_slugs, lambda { |entity_slugs|
      # limiting the number of filtering items
      entity_slugs = entity_slugs.first(10)
      joins(entities_products: :entity)
        .where('entities.slug IN (?)', entity_slugs)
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
