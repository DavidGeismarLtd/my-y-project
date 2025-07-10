module SvgLogoHelper
  def svg_logo(name)
    svg_str = File.read(
      File.join(
        Rails.root,
        'app',
        'assets',
        'images',
        'svg',
        "#{name}.svg"
      )
    )

    parsed_html = Nokogiri::HTML.parse(svg_str)
    svg_node = parsed_html.css('svg').first
    raw svg_node.to_html
  end
end
