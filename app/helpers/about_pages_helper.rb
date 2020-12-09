module AboutPagesHelper
  def about_pages_with_path
    I18n.t("about_pages").each do |item|
      { name: item[:name], path: item[:path] }
    end
  end
end
