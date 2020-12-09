module CategoryHelper
  def format_category_name(name)
    return name.upcase if name == 'dpc'

    name.capitalize
  end

  def categories_with_path
    dropdown_items = Category.all.map do |cat|
      { name: I18n.t("categories.name.plural.#{cat.name}"), path: programs_path(cat: cat.name) }
    end
    dropdown_items = dropdown_items.sort_by { |item| item[:name] }
    dropdown_items << { name: I18n.t('categories.name.plural.all_programs'), path: programs_path }
  end

  def link_to_category_tag(name, mode = 'plural', klass = nil)
    link_to(
      t("categories.name.#{mode}.#{name}"),
      programs_path(cat: name),
      class: "tag mx-1 #{klass}"
    )
  end
end
