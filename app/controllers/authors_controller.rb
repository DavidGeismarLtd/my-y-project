class AuthorsController < ApplicationController
  skip_before_action :authenticate_user!
  def index
    return render_maglev_page('authors') if maglev_site_enabled?

    page = Page.includes(editable_fields: :text_translations).where(name: 'authors').first
    editables_config = {
      value: page.editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    @authors = Author.joins(:products)
                     .where(
                       'products.publication_status ->> ? = ?', I18n.locale, 'true'
                     )
                     .uniq
  end

  def show
    @author = Author.friendly.find(params[:id])
  end
end
