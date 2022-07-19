module ProductInformationsSupport
  extend ActiveSupport::Concern
  included do
    has_one_attached :course_program_pdf, dependent: :detach
    has_one_attached :image_cover, dependent: :detach
    has_one_attached :og_image, dependent: :detach
    has_many :arguments_argumentables, as: :argumentable
    has_many :arguments, through: :arguments_argumentables
    validates_with EmbeddedVideoValidator
    validate :limit_arguments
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
      less_than: 1.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }

    translates :yunoo_title, type: :string, fallback_proc: proc { ActsAsTenant.current_tenant&.default_locale&.to_sym }
    translates :description, :prerequisites, :goals, type: :text
    translates :header_video, :headline, :short_description, type: :string
    translates :main_video, type: :string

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
  end

  def limit_arguments
    if arguments.count > 3
      errors.add(
        :max_arguments_limit,
        'Vous ne pouvez pas avoir plus de 3 arguments de vente'
      )
    end
  end

  def youtube_main_video
    main_video if main_video&.include?('youtube')
  end

  def vimeo_main_video
    main_video if main_video&.include?('vimeo')
  end
end
