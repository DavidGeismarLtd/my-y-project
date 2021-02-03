module HelpPagesHelper
  def help_pages_with_path
    I18n.t('help_pages').each do |item|
      { name: item[:name], path: item[:path] }
    end
  end
end
