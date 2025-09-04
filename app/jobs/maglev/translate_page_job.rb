module Maglev
  class TranslatePageJob < ApplicationJob
    queue_as :default

    def perform(page_id, target_locale, default_locale)
      page = Maglev::Page.find(page_id)
      context = ::Maglev::ServiceContext.new(site: page.site)
      Maglev.services(context: context).translate_page.call(
        page: page, 
        locale: target_locale, 
        source_locale: default_locale
     )
      # Maglev::TranslatePageService.call(
      #   page: page, 
      #   locale: target_locale, 
      #   source_locale: default_locale
      # )
    end
  end
end
