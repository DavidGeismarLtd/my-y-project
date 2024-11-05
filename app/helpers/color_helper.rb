module ColorHelper
  # Convert a hex color to an rgba color with a given opacity
  def hex_color_to_rgba(hex, opacity)
    return '' unless hex

    matches = hex.match(/^#(..)(..)(..)$/)

    return '' unless matches

    rgb = matches.captures.map(&:hex)
    "rgba(#{rgb.join(', ')}, #{opacity})"
  end

  def primary_color_accent(primary_color, factor = 0.8)
    darken_color(primary_color, factor)
  end

  # Helper method to darken a hex color by a specified factor
  def darken_color(color, factor = 0.8)
    # Convert hex color to RGB components
    r = (color[1..2].hex * factor).round
    g = (color[3..4].hex * factor).round
    b = (color[5..6].hex * factor).round

    # Ensure values are within 0-255 range and format them back to hex
    format('#%02X%02X%02X', *[r, g, b].map { |c| c.clamp(0, 255) })
  end
end
