class StaticPagesController < ApplicationController
  include Cart
  skip_before_action :authenticate_user!, except: %i[thank_you]
  helper_method :categories,
                :featured_programs,
                :home_editables,
                :our_mission_editables

  def our_mission; end

  def home; end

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

  def our_mission_editables
    @our_mission_editables ||= EditableFieldsCollection.new(
      value: editable_fields
    )
  end

  private

  def editable_fields
    @editable_fields ||= Page.find_by(name: params[:action]).editable_fields
  end
end
