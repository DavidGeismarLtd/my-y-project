class AuthorsController < ApplicationController
  skip_before_action :authenticate_user!
  def index
    page = Page.includes(editable_fields: :text_translations).where(name: 'authors').first
    editables_config = {
      value: page.editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    @authors = Author.joins(products: :string_translations)
                     .where(
                       string_translations: {
                         translatable_type: 'Product',
                         key: 'publication_status',
                         value: 'published',
                         locale: I18n.locale
                       }
                     ).uniq
  end

  def show
    @author = Author.friendly.find(params[:id])
  end
end
