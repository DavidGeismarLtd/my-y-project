class StaticPagesController < ApplicationController
  skip_before_action :authenticate_user!, except: %i[thank_you]
  before_action :get_editable_fields, only: %i[our_mission]
  helper_method :categories, :featured_programs, :home_editables
  include Cart

  def our_mission
    @categories = Category.all
    @editables =
      EditableFieldsCollection.new(
        {
          value: @editable_fields
        }
      )
  end

  def home
  end

  def thank_you
    empty_cart
  end

  def categories
    @categories ||= Category.all
  end

  def featured_programs
    @featured_programs ||= Program.featured
  end

  def home_editables
    @home_editables ||= EditableFieldsCollection.new(
      home_description: categories,
      value: editable_fields
    )
  end

  private

  def editable_fields
    @editable_fields ||= Page.find_by(name: params[:action]).editable_fields
  end
end
