module SeoSupport
  extend ActiveSupport::Concern
  SEO_TITLE_RECOMMENDED_CHAR_LIMIT = 60
  included do
    # no fallback_proc

    translates :meta_description, :og_description, type: :text, ransack: false
    translates :seo_title, :og_title, :og_image, type: :string, ransack: false

    extend FriendlyId
    friendly_id :slug, use: [:scoped], scope: :account_id

    validates :slug, presence: true, if: :published_in_any_locale?
    validates :slug, uniqueness: { scope: :account_id }, allow_blank: true
    validates :slug, format: { with: /\A[a-z0-9\-]+\z/, message: :invalid_slug_format }, allow_blank: true
    validates :slug, length: { maximum: 100 }, allow_blank: true

    before_validation :normalize_slug, if: :slug_changed?
  end

  def should_generate_new_friendly_id?
    # Never auto-generate - we want manual control
    false
  end

    # SEO defaults chosen based on https://www.thoughtshift.co.uk/pimp-my-serp-are-open-graph-og-tags-more-important-than-meta-data/
  def seo_title_with_default
    return seo_title if seo_title.present?

    return unless yunoo_title

    ActionController::Base.helpers.strip_tags(yunoo_title[0..SEO_TITLE_RECOMMENDED_CHAR_LIMIT])
  end


  def meta_description_with_default
    return meta_description if meta_description.present?

    return unless description

    ActionController::Base.helpers.strip_tags(description)[0..155]
  end

  def og_title_with_default
    return og_title if og_title.present?

    return unless yunoo_title

    ActionController::Base.helpers.strip_tags(yunoo_title[0..95])
  end

  def og_description_with_default
    return og_description if og_description.present?

    return unless description

    ActionController::Base.helpers.strip_tags(description)[0..200]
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

  private

  def normalize_slug
    return if slug.blank?

    self.slug = slug.strip.downcase.gsub(/[^a-z0-9\-]/, '-').gsub(/-+/, '-').gsub(/^-|-$/, '')
  end

  def published_in_any_locale?
    return false unless respond_to?(:publication_status)

    publication_status.present? && publication_status.values.any? { |status| status == true || status == 'true' }
  end


end
