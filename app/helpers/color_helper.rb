module ColorHelper
  def hex_color_to_rgba(hex, opacity)
    return '' unless hex

    matches = hex.match(/^#(..)(..)(..)$/)

    return '' unless matches

    rgb = matches.captures.map(&:hex)
    "rgba(#{rgb.join(', ')}, #{opacity})"
  end
end
