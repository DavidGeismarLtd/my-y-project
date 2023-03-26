module SeoSupport
  extend ActiveSupport::Concern
  SEO_TITLE_RECOMMENDED_CHAR_LIMIT = 60
  included do
    # no fallback_proc
    translates :slug, type: :string, ransack: false

    translates :meta_description, :og_description, type: :text, fallback_proc: proc {
      ActsAsTenant.current_tenant&.default_locale&.to_sym
    }, ransack: false
    translates :seo_title, :og_title, :og_image, type: :string, fallback_proc: proc {
      ActsAsTenant.current_tenant&.default_locale&.to_sym
    }, ransack: false

    extend FriendlyId

    friendly_id :yunoo_title, use: %i[scoped mobility], scope: :account_id
  end
  # SEO defaults chosen based on https://www.thoughtshift.co.uk/pimp-my-serp-are-open-graph-og-tags-more-important-than-meta-data/
  def seo_title_with_default
    return seo_title if seo_title.present?

    return unless yunoo_title

    yunoo_title[0..SEO_TITLE_RECOMMENDED_CHAR_LIMIT]
  end

  def meta_description_with_default
    return meta_description if meta_description.present?

    return unless description

    ActionView::Base.full_sanitizer.sanitize(description)[0..155]
  end

  def og_title_with_default
    return og_title if og_title.present?

    return unless yunoo_title

    yunoo_title[0..95]
  end

  def og_description_with_default
    return og_description if og_description.present?

    return unless description

    ActionView::Base.full_sanitizer.sanitize(description)[0..200]
  end

  def og_image_with_default
    return og_image.url if og_image&.attached?

    image_fallbacks
  end

  def image_fallbacks
    return image_cover.url if image_cover.attached?

    case learning_item.class.to_s.underscore.split('/').first
    when 'three_sixty_learning'
      return "#{learning_item.default_lms_image['url']}&w=1200&h=630" if learning_item.default_lms_image['url'].present?
    when 'rise_up'
      if learning_item.is_a?(RiseUp::Training)
        return learning_item.banner if learning_item.banner
        return learning_item.img if learning_item.img
      end
    end
    Product::DEFAULT_IMG_COVER
  end

  # should not generate if new record
  # Operation to create a new Product
  # folder operations/models
  # operations/products/create_operation.rb
  # class Operations::Products::CreateOperation
  # def call(input: strong_params,context: {account: account_id} )
  # return object active model Monade DryStruct -> une Struct avec de la validation success, errors
  # Struct.new(:success, :errors, :data)
  def should_generate_new_friendly_id?
    return true if slug.blank?

    yunoo_title_changed? || super
  end
end
