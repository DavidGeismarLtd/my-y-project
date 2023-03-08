module ProductInformationsSupport
  extend ActiveSupport::Concern
  RICH_TEXT_FIELDS = %i[description goals prerequisites]
  included do
    has_one_attached :course_program_pdf, dependent: :detach
    has_one_attached :image_cover, dependent: :detach
    has_one_attached :image_cover_3x1, dependent: :detach
    has_one_attached :image_cover_2x1, dependent: :detach
    has_one_attached :image_cover_5x2, dependent: :detach
    has_one_attached :og_image, dependent: :detach
    validates_with EmbeddedVideoValidator
    validates :ranking_percentage, numericality: {
      only_integer: true,
      greater_than_or_equal_to: 0,
      less_than_or_equal_to: 100
    }, allow_blank: true
    # numericality validation offers better errors messages than inclusion: 0..100
    validates :course_program_pdf, content_type: %i[pdf], size: {
      less_than: 1.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }
    validates :image_cover, content_type: %i[png jpg jpeg], size: {
      less_than: 2.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }

    validates :image_cover_3x1, content_type: %i[png jpg jpeg], size: {
      less_than: 2.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }, aspect_ratio: :is_3_1

    validates :image_cover_2x1, content_type: %i[png jpg jpeg], size: {
      less_than: 2.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }, aspect_ratio: :is_2_1

    validates :image_cover_5x2, content_type: %i[png jpg jpeg], size: {
      less_than: 2.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }, aspect_ratio: :is_5_2

    translates :yunoo_title, type: :string, fallback_proc: proc { ActsAsTenant.current_tenant&.default_locale&.to_sym }
    translates :description, :prerequisites, :goals, type: :text
    translates :short_description, type: :string
    translates :header_video, :headline, type: :string, ransack: false
    translates :main_video, type: :string, ransack: false

    localy_validates(
      :headline,
      :yunoo_title,
      :short_description,
      :description,
      presence: true,
      if: lambda { |record|
        locale_to_validate = record.current_locale_to_validate || I18n.locale
        record.send("publication_status_#{locale_to_validate}") == 'published'
      }
    )
    # before_save do
    #   sanitize_rich_text_fields
    # end
  end

  # def sanitize_rich_text_fields
  #   RICH_TEXT_FIELDS.each do |rt_field|
  #     if send(rt_field).changed?
  #       send("#{rt_field}=", send(rt_field).gsub(/<div>\s*(<br>\s*)*<\/div>\z|<div>\s*<\/div>\z/, ""))
  #       send("#{rt_field}=", sanitize(send(rt_field))
  #     end
  #   end
  # end

  def youtube_main_video
    main_video if main_video&.include?('youtube')
  end

  def vimeo_main_video
    main_video if main_video&.include?('vimeo')
  end

  def short_yunoo_title
    yunoo_title.truncate(69)
  end
end
