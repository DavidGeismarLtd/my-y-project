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
    validates :course_program_pdf, content_type: %i[pdf], size: {
      less_than: 1.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }
    validates :image_cover, content_type: %i[png jpg jpeg], size: {
      less_than: 1.megabytes,
      message: I18n.t('activerecord.errors.models.file_size_to_big')
    }

    translates :description, :prerequisites, :goals, type: :text, fallback_proc: proc {
      ActsAsTenant.current_tenant&.default_locale&.to_sym
    }
    translates :header_video, :headline, :yunoo_title, :short_description, type: :string, fallback_proc: proc {
      ActsAsTenant.current_tenant&.default_locale&.to_sym
    }
    translates :main_video, type: :string
    validates :headline, :yunoo_title, :short_description, :description, presence: true, if: :published?
    validate  :validates_mobility_attributes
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
  
  def published?
    publication_status == 'published'
  end
end
