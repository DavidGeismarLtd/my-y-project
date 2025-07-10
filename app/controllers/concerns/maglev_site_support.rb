module MaglevSiteSupport
  extend ActiveSupport::Concern

  included do
    include Maglev::StandaloneSectionsConcern

    rescue_from ActionController::RoutingError do
      redirect_to '/404'
    end

    before_action :redirect_maglev_home_to_default_locale, if: :maglev_home?
    before_action :fetch_maglev_site_scoped_sections, if: :maglev_layout?

    helper_method :maglev_layout?
    helper_method :within_maglev_engine?
    helper_method :hybrid_maglev_page?
    helper_method :maglev_site_enabled?

    private

    def fetch_maglev_dummy_page(path: 'index')
      @fetch_maglev_page ||= maglev_services.fetch_page.call(
        path:, # the index page is considered as the default layout.
        locale: content_locale,
        default_locale: default_content_locale,
        fallback_to_default_locale:
      )
    end
  end

  def maglev_site_enabled?
    current_tenant.maglev_site.present?
  end

  def maglev_layout?
    params[:maglev_layout] && maglev_site_enabled?
  end

  def maglev_home?
    maglev_layout? && params[:path] == 'index' && params[:locale].blank?
  end

  def within_maglev_engine?
    controller_path.starts_with?('maglev/')
  end

  def maglev_preview?
    controller_path == 'maglev/page_preview'
  end

  def hybrid_maglev_page?
    # maglev page can fails withs split error
    # this means your new page was not spaced in locale
    maglev_site_enabled? && maglev_page && !maglev_page.visible?
  end

  def render_maglev_page(path)
    request.params[:path] = [params[:locale], path].compact.join('/')
    Maglev::PagePreviewController.dispatch(:index, request, response)
  end

  def redirect_maglev_home_to_default_locale
    redirect_to maglev_services.get_page_fullpath.call(path: 'index', locale: default_locale)
  end
end
