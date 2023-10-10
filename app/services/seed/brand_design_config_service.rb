require 'miro'

module Seed
  class BrandDesignConfigService < ApplicationService
    attr_accessor :domain, :logo_url

    def initialize(domain: nil, logo_url: nil)
      raise ArgumentError, 'You must provide either a domain or a logo_url' if logo_url.nil? && domain.nil?

      Clearbit.key = ENV.fetch('CLEARBIT_KEY')
      self.domain = domain
      self.logo_url = logo_url
    end

    def call
      logo = logo_url || get_logo_url_from_clearbit(domain)
      background_gradient_start, btn_primary_background_color, btn_secondary_background_color = extract_colors_from_logo(logo)

      {
        background_gradient_start:,
        background_gradient_end: generate_gradient_end_color(background_gradient_start),
        base_text_color: '#000000',
        text_color_on_gradient: determine_text_color(background_gradient_start),
        btn_primary_background_color:,
        btn_primary_text_color: determine_text_color(btn_primary_background_color),
        btn_secondary_background_color:,
        btn_secondary_text_color: determine_text_color(btn_secondary_background_color)
      }
    end

    private

    def determine_text_color(background_color_hex)
      r = background_color_hex[1..2].to_i(16) / 255.0
      g = background_color_hex[3..4].to_i(16) / 255.0
      b = background_color_hex[5..6].to_i(16) / 255.0

      luminance = (0.299 * r) + (0.587 * g) + (0.114 * b)

      luminance > 0.5 ? '#000000' : '#ffffff'
    end

    def to_hex(color)
      if color.is_a?(Color::RGB)
        color.html
      elsif color.is_a?(String) && color.start_with?('rgb(')
        r, g, b = color.match(/rgb\((\d+),(\d+),(\d+)\)/).captures.map(&:to_i)
        Color::RGB.new(r, g, b).html
      else
        color
      end
    end

    def get_logo_url_from_clearbit(domain)
      response = Clearbit::Company.find(domain:)

      response['logo']
    end

    def extract_colors_from_logo(logo)
      image_url = logo
      begin
        image_path = "tmp/#{File.basename(image_url)}"
        File.binwrite(image_path, URI.open(image_url).read)
      rescue OpenURI::HTTPError
        image_path = 'app/assets/images/yunoo_logo.png'
      end

      # Use the local path with Miro
      all_colors = Miro::DominantColors.new(image_path).to_hex

      # Filter out white or near-white colors
      non_white_colors = all_colors.reject do |color|
        r = color[1..2].to_i(16)
        g = color[3..4].to_i(16)
        b = color[5..6].to_i(16)
        r > 240 && g > 240 && b > 240
      end

      # Clean up the temporary image
      File.delete(image_path) if File.exist?(image_path)

      # Extract colors
      background_gradient_start = non_white_colors.first || '#3498db' # Default to a shade of blue
      btn_primary_background_color = non_white_colors.find do |color|
        color_distance(background_gradient_start, color) > 100
      end || '#e74c3c' # Default to a shade of red
      btn_secondary_background_color = non_white_colors.find do |color|
        color_distance(background_gradient_start,
                       color) > 100 && color_distance(btn_primary_background_color, color) > 100
      end || '#2ecc71' # Default to a shade of green

      [background_gradient_start, btn_primary_background_color, btn_secondary_background_color]
    end

    def color_distance(color1, color2)
      r1 = color1[1..2].to_i(16)
      g1 = color1[3..4].to_i(16)
      b1 = color1[5..6].to_i(16)
      r2 = color2[1..2].to_i(16)
      g2 = color2[3..4].to_i(16)
      b2 = color2[5..6].to_i(16)
      Math.sqrt(((r2 - r1)**2) + ((g2 - g1)**2) + ((b2 - b1)**2))
    end

    def generate_gradient_end_color(hex_color)
      # Convert hex to RGB
      r = hex_color[1..2].to_i(16)
      g = hex_color[3..4].to_i(16)
      b = hex_color[5..6].to_i(16)

      # Darken the color by 20%
      r = [(r * 0.8).round, 0].max
      g = [(g * 0.8).round, 0].max
      b = [(b * 0.8).round, 0].max

      # Convert RGB back to hex
      format('#%02x%02x%02x', r, g, b)
    end
  end
end
