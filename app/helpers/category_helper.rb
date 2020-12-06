module CategoryHelper
  def format_category_name(name)
    return name.upcase if name == 'dpc'
    name.capitalize
  end

  def category_name_to_icon(name)
    mapping = {
      'dpc' => 'recycle',
      'attestation universitaire' => 'bookmark',
      'masterclass' => 'star'
    }
    icon_name = mapping[name] || 'recycle'
    icon_name
  end

  def categories_with_path
    acc = [{ name: 'all_programs', path: programs_path }]
    Category.all.reduce(acc) do |all_categories, category|
      all_categories.push({ name: category.name, path: programs_path(cat: category.name) })
    end
  end

  def link_to_category_tag(name, mode = 'plural', klass = nil)
    link_to(
      t("categories.name.#{mode}.#{name}"),
      programs_path(cat: name),
      class: "tag mx-1 #{klass}"
    )
  end
end
