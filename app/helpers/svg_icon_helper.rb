module SvgIconHelper
  def svg_icon(
    name:,
    classes: '',
    width: nil,
    height: nil,
    fill: nil,
    stroke: nil,
    data_attributes: nil
  )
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
    set_attributes(
      svg_node,
      svg_details(width, height, fill, stroke)
    )
    add_data_attributes(svg_node, data_attributes) if data_attributes
    add_classes(svg_node, classes) unless classes.empty?

    if fill
      svg_node.css('path').each do |path|
        path['fill'] = fill
      end
    end

    raw svg_node.to_html
  end

  private

  def base_details(width, height)
    {
      'width' => width,
      'height' => height
    }
  end

  def svg_details(width, height, fill, stroke)
    details = {}
    details.merge!('width' => width) if width
    details.merge!('height' => height) if height
    details.merge!('fill' => fill) if fill
    details.merge!('stroke' => stroke) if stroke
    details
  end

  def set_attributes(node, attributes)
    attributes.each do |k, v|
      node.set_attribute(k, v)
      node.remove_attribute(k) if node.has_attribute?(k) && v.nil?

      path = node.css('path').first

      if path.has_attribute?(k) && v.nil?
        path.remove_attribute(k)
      else
        path.set_attribute(k, v)
      end
    end
  end

  def add_data_attributes(node, data = {})
    data.each do |key, value|
      node[key] = value
    end
  end

  def add_classes(node, classes)
    node['class'] = [node['class'], classes].compact.join(' ')
  end
end
