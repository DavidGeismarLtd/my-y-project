class StaticPagesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[home about]
  before_action :get_editable_fields, only: %i[home about]
  include Cart

  def about
    @categories = Category.all
    @editables = EditableFieldsCollection.new({
                                                value: @editable_fields
                                              })

  end

  def home
    @categories = Category.all
    @featured_programs = Program.featured
    editables_config = {
      description: @categories,
      value: @editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def thank_you
    empty_cart
  end

  private

  def get_editable_fields
    @editable_fields = Page.find_by_name(params[:action]).editable_fields
  end
end
