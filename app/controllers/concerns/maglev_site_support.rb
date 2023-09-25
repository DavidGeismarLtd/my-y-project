module MaglevSiteSupport
  extend ActiveSupport::Concern

  included do
    include Maglev::StandaloneSectionsConcern

    before_action :fetch_maglev_site_scoped_sections, if: :maglev_layout?

    helper_method :maglev_layout?
    helper_method :within_maglev_engine?
  end

  private

  def maglev_site_enabled?
    current_tenant.maglev_site.present?
  end

  def maglev_layout?
    params[:maglev_layout] && maglev_site_enabled?
  end

  def within_maglev_engine?
    controller_path.starts_with?('maglev/')
  end

  def fetch_maglev_dummy_page
    @fetch_maglev_page ||= maglev_services.fetch_page.call(
      path: 'index', # the index page is considered as the default layout.
      locale: content_locale,
      default_locale: default_content_locale,
      fallback_to_default_locale:
    )
  end

  def render_maglev_page(path)
    request.params[:path] = [params[:locale], path].compact.join('/')
    Maglev::PagePreviewController.dispatch(:index, request, response)
  end
end
