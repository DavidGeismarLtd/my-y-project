# EmbeddedVideoValidator
# This class is a custom validator for Rails models to validate video URLs.
# It supports validation for Loom, YouTube, and Vimeo video URLs.
class EmbeddedVideoValidator < ActiveModel::Validator
  # Constant hash containing URL patterns for different video providers.
  # Each provider has a pattern for 'watch' and 'embed' URLs.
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
    },
    kumullus: {
      watch: 'https://airapi.kumullus.com/api/v1/kumullus/',
      embed: 'https://airapi.kumullus.com/api/v1/kumullus/'
    }
  }.freeze

  # An array of video attributes that will be checked by the validator.
  VIDEO_ATTRIBUTES = %i[
    preview_video_url
    header_video
    main_video
    embeddable_url
  ].freeze

  # validate is the entry point for the validation process.
  # It's called automatically by Rails when validating a model.
  def validate(record)
    validate_preview_video_format(record, video_attributes(record))
  end

  private

  # Extracts the video attributes present in the record that need validation.
  def video_attributes(record)
    VIDEO_ATTRIBUTES.select { |attr| record.respond_to?(attr) }
  end

  # Validates the format of the video URLs in the provided video attributes.
  def validate_preview_video_format(record, video_attributes = [])
    video_attributes.each do |video_attribute|
      validate_video_format(record, video_attribute) if record.send(video_attribute).present?
    end
  end

  # Checks if the video URL corresponds to any of the supported providers.
  # If not, adds an error to the record.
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

  # Validates and transforms the video URL from 'watch' format to 'embed' format.
  # Adds an error if the URL is not in the correct format.
  def validate_video_format_for_provider(record, video_attribute, provider)
    if provider == :youtube
      url = record.send(video_attribute)
      video_id = extract_youtube_id(url)
      if video_id
        embed_url = "https://www.youtube.com/embed/#{video_id}"
        record.send("#{video_attribute}=", embed_url)
        return
      end
    elsif provider == :kumullus
      url = record.send(video_attribute)
      unless url.include?(VIDEO_URL_PATTERNS[:kumullus][:watch])
        record.errors.add(
          "#{provider}_wrong_format".to_sym,
          I18n.t("embedded_videos.#{provider}.wrong_format")
        )
      end
      return
    end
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

  def extract_youtube_id(url)
    uri = URI.parse(url)
    return nil unless uri.host.include?('youtube.com')

    CGI.parse(uri.query)['v'].first if uri.query
  end
end
