# embedded video validator
class EmbeddedVideoValidator < ActiveModel::Validator
  VIDEO_URL_PATTERNS = {
    loom: {
      watch: 'https://www.loom.com/share/',
      embed: 'https://www.loom.com/embed/'
    },
    youtube: {
      watch: 'https://www.youtube.com/watch/',
      embed: 'https://www.youtube.com/embed/'
    },
    vimeo: {
      watch: 'https://vimeo.com/',
      embed: 'https://player.vimeo.com/video/'
    }
  }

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
      validate_video_format(record, video_attribute) if record.send(video_attribute).present?
    end
  end

  def validate_video_format(record, video_attribute)
    VIDEO_URL_PATTERNS.keys.each do |provider|
      return validate_video_format_for_provider(record, video_attribute, provider) if
        record.send(video_attribute).include?(provider.to_s)
    end

    record.errors.add(
      :unsupported_format_or_provider,
      I18n.t('embedded_videos.wrong_format')
    )
  end

  def validate_video_format_for_provider(record, video_attribute, provider)
    url = record.send(video_attribute).split('?').first
    url.gsub! VIDEO_URL_PATTERNS[provider][:watch], VIDEO_URL_PATTERNS[provider][:embed]
    record.send "#{video_attribute}=", url
    return if url.include? VIDEO_URL_PATTERNS[provider][:embed]

    record.errors.add(
      "#{provider}_wrong_format".to_sym,
      I18n.t(
        "embedded_videos.#{provider}.wrong_format",
        embed_pattern: VIDEO_URL_PATTERNS[provider][:embed],
        watch_pattern: VIDEO_URL_PATTERNS[provider][:watch]
      )
    )
  end
end
