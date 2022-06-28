# embedded video validator
class EmbeddedVideoValidator < ActiveModel::Validator
  VIDEO_ATTRIBUTES = %i[
    preview_video_url
    header_video
    main_video
  ].freeze
  def validate(record)
    validate_preview_video_format(record, video_attributes(record))
  end

  private

  def video_attributes(record)
    VIDEO_ATTRIBUTES.select { |attr| record.respond_to?(attr) }
  end

  def validate_preview_video_format(record, video_attributes = [])
    video_attributes.each do |video_attribute|
      validate_format_for_provider(record, video_attribute) if record.send(video_attribute).present?
    end
  end

  def validate_format_for_provider(record, video_attribute)
    return validate_video_format_for(record, video_attribute, 'vimeo') if record.send(video_attribute).include?('vimeo')

    if record.send(video_attribute).include?('youtube')
      return validate_video_format_for(record, video_attribute, 'youtube')
    end

    record.errors.add(
      :unsupported_format_or_provider,
      I18n.t('embedded_videos.wrong_format')
    )
  end

  def validate_video_format_for(record, video_attribute, provider)
    case provider
    when 'youtube'
      unless record.send(video_attribute).include?('https://www.youtube.com/embed/')
        record.errors.add(
          :youtube_wrong_format,
          I18n.t('embedded_videos.youtube.wrong_format')
        )
      end
    when 'vimeo'
      unless record.send(video_attribute).include?('https://player.vimeo.com/')
        record.errors.add(
          :vimeo_wrong_format,
          I18n.t('embedded_videos.vimeo.wrong_format')
        )
      end
    end
  end
end
