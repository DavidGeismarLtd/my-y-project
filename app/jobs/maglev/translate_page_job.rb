module Maglev
  class TranslatePageJob < ApplicationJob
    queue_as :default

    def perform(page_id, target_locale, default_locale)
      page = Maglev::Page.find(page_id)
      Maglev::TranslatePageService.call(page, target_locale, default_locale)
    end
  end
end
