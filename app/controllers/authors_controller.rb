class AuthorsController < ApplicationController
  skip_before_action :authenticate_user!
  include CatalogScoped
  include CatalogAccessVerification
  def index
    return render_maglev_page('authors') if maglev_site_enabled?

    page = Page.includes(editable_fields: :text_translations).where(name: 'authors').first
    editables_config = {
      value: page.editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    @authors = Author.published_products_in_catalog(@catalog, I18n.locale)
  end

  def show
    @author = Author.friendly.find(params[:id])
  end
end
