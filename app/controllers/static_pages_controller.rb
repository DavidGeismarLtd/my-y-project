# frozen_string_literal: true

class StaticPagesController < ApplicationController
  skip_before_action :authenticate_user!, except: %i[thank_you]
  before_action :get_editable_fields, only: %i[our_mission home scientific_expertise thank_you pedagogical_method financing]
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
    @categories = Category.all
    @featured_programs = Program.featured
    editables_config = {
      home_description: @categories,
      value: @editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def scientific_expertise
    @editables =
      EditableFieldsCollection.new(
        {
          value: @editable_fields
        }
      )
  end

  def thank_you
    @editables =
      EditableFieldsCollection.new(
        {
          value: @editable_fields
        }
      )
    empty_cart
  end

  def pedagogical_method
    @editables =
      EditableFieldsCollection.new(
        {
          value: @editable_fields
        }
      )
  end

  def financing
    @editables =
      EditableFieldsCollection.new(
        {
          value: @editable_fields
        }
      )
  end

  private

  def get_editable_fields
    @editable_fields = Page.find_by(name: params[:action]).editable_fields
  end
end
