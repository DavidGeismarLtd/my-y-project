class EntitiesController < ApplicationController
  skip_before_action :authenticate_user!
  include CatalogAccessVerification
  def index
    # return render_maglev_page('authors') if maglev_site_enabled?

    # page = Page.includes(editable_fields: :text_translations).where(name: 'authors').first
    # editables_config = {
    #   value: page.editable_fields
    # }
    # check authorization
    authorize Entity
    @entities = Entity.with_published_products_in_catalog(@catalog, I18n.locale).ordered
  end

  def show
    # authorize
    authorize Entity
    @entity = Entity.friendly.find(params[:id])
  end
end
