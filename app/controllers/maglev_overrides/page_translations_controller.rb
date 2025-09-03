module MaglevOverrides
  class PageTranslationsController < ::Maglev::Api::PageTranslationsController
    def create
      Maglev::TranslatePageJob.perform_later(params[:page_id], params[:locale], maglev_site.default_locale_prefix.to_s)
      head :accepted
    end
  end
end