module ProductRepository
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

    scope :filter_by_skill, lambda { |skill_id|
      joins(
        "JOIN learning_items_skills
          ON products.learning_item_id = learning_items_skills.learning_item_id"
      )
        .where('learning_items_skills.skill_id = (?)', skill_id)
        .where('learning_items_skills.visible = (?)', true)
    }

    scope :filter_by_language, lambda { |language_id|
      includes(:languages_products)
        .where('languages_products.language_id': language_id)
    }

    scope :filter_by_stripe_checkout_modes, lambda { |stripe_checkout_modes|
      where(
        stripe_checkout_mode: stripe_checkout_modes
      )
    }

    scope :filter_by_stripe_checkout_mode, lambda { |stripe_checkout_mode|
      where(stripe_checkout_mode: stripe_checkout_mode)
    }

    scope :filter_by_skills, lambda { |skill_ids|
      # limiting the number of filtering items
      skill_ids = skill_ids.first(10)
      joins(
        "JOIN learning_items_skills
          ON products.learning_item_id = learning_items_skills.learning_item_id"
      )
        .where('learning_items_skills.skill_id IN (?)', skill_ids)
        .where('learning_items_skills.visible = (?)', true)
    }

    scope :filter_by_languages, lambda { |language_ids|
      # limiting the number of filtering items
      languages_ids = language_ids.first(10)
      includes(:languages_products)
        .where('languages_products.language_id IN (?)', language_ids)
    }
  end
end
