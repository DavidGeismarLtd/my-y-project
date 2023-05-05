class AuthorsController < ApplicationController
  skip_before_action :authenticate_user!
  def index
    page = Page.includes(editable_fields: :text_translations).where(name: 'authors').first
    editables_config = {
      value: page.editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    @authors = Author.all
  end

  def show
    @author = Author.find(params[:id])
  end
end
