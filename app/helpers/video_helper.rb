# frozen_string_literal: true

require "uri"
require "cgi"

module VideoHelper
  # Helper to modify video URL for autoplay and loop across different platforms
  def get_video_url(base_url, autoplay_enabled, loop_enabled = false)
    autoplay_params = autoplay_enabled ? true : false
    loop_params = loop_enabled ? true : false

    if base_url.include?("youtube.com") || base_url.include?("youtu.be")
      # YouTube parameters - convert to embed format
      video_id = extract_youtube_video_id(base_url)
      if video_id
        base_embed_url = "https://www.youtube.com/embed/#{video_id}"
        if autoplay_params || loop_params
          params = []
          params << "autoplay=1&mute=1" if autoplay_params
          params << "loop=1&playlist=#{video_id}" if loop_params
          params << "controls=0&modestbranding=1" if autoplay_params
          "#{base_embed_url}?#{params.join('&')}"
        else
          base_embed_url
        end
      else
        separator = base_url.include?("?") ? "&" : "?"
        if autoplay_params || loop_params
          params = []
          params << "autoplay=1&mute=1" if autoplay_params
          params << "loop=1" if loop_params
          params << "controls=0&modestbranding=1" if autoplay_params
          "#{base_url}#{separator}#{params.join('&')}"
        else
          base_url
        end
      end
    elsif base_url.include?("dailymotion.com")
      # Dailymotion parameters - convert to embed format
      video_id = extract_dailymotion_video_id(base_url)
      if video_id
        base_embed_url = "https://geo.dailymotion.com/player.html?video=#{video_id}"
        if autoplay_params || loop_params
          params = []
          params << "autoplay=1&mute=1" if autoplay_params
          params << "loop=1" if loop_params
          params << "controls=0&ui-logo=0" if autoplay_params
          "#{base_embed_url}&#{params.join('&')}"
        else
          base_embed_url
        end
      else
        separator = base_url.include?("?") ? "&" : "?"
        if autoplay_params || loop_params
          params = []
          params << "autoplay=1&mute=1" if autoplay_params
          params << "loop=1" if loop_params
          params << "controls=0&ui-logo=0" if autoplay_params
          "#{base_url}#{separator}#{params.join('&')}"
        else
          base_url
        end
      end
    else
      # For other platforms, try generic autoplay and loop parameters
      separator = base_url.include?("?") ? "&" : "?"
      if autoplay_params || loop_params
        params = []
        params << "autoplay=1&mute=1" if autoplay_params
        params << "loop=1" if loop_params
        "#{base_url}#{separator}#{params.join('&')}"
      else
        base_url
      end
    end
  end

  private

  # Extract YouTube video ID from various YouTube URL formats
  def extract_youtube_video_id(url)
    # Handle different YouTube URL formats:
    # https://www.youtube.com/watch?v=VIDEO_ID
    # https://youtu.be/VIDEO_ID
    # https://www.youtube.com/embed/VIDEO_ID
    # https://www.youtube.com/v/VIDEO_ID

    if url.include?("youtube.com/watch")
      # Extract from watch URLs
      uri = URI.parse(url)
      params = CGI.parse(uri.query || "")
      params["v"]&.first
    elsif url.include?("youtu.be/")
      # Extract from short URLs
      uri = URI.parse(url)
      uri.path.split("/").last
    elsif url.include?("youtube.com/embed/")
      # Extract from embed URLs
      uri = URI.parse(url)
      uri.path.split("/").last
    elsif url.include?("youtube.com/v/")
      # Extract from v URLs
      uri = URI.parse(url)
      uri.path.split("/").last
    end
  rescue URI::InvalidURIError
    nil
  end

  # Extract Dailymotion video ID from various Dailymotion URL formats
  def extract_dailymotion_video_id(url)
    # Handle different Dailymotion URL formats:
    # https://www.dailymotion.com/video/x9lnf4s
    # https://dailymotion.com/video/x9lnf4s
    # https://geo.dailymotion.com/player.html?video=x9lnf4s

    if url.include?("dailymotion.com/video/")
      # Extract from standard video URLs
      uri = URI.parse(url)
      uri.path.split("/").last
    elsif url.include?("geo.dailymotion.com/player.html")
      # Extract from embed URLs
      uri = URI.parse(url)
      params = CGI.parse(uri.query || "")
      params["video"]&.first
    end
  rescue URI::InvalidURIError
    nil
  end
end
