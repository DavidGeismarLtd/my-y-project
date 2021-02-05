# frozen_string_literal: true

class StaticPagesController < ApplicationController
  STANDARD_EDITABLE_PAGES = %i[
    scientific_expertise
    pedagogical_method
    financing
    legal_notice
    confidentiality
    terms
  ].freeze

  skip_before_action :authenticate_user!, except: %i[thank_you]
  before_action :get_editable_fields, only: STANDARD_EDITABLE_PAGES + %i[our_mission home thank_you]
  include Cart

  STANDARD_EDITABLE_PAGES.each do |page_name|
    define_method(page_name) do
      @editables =
        EditableFieldsCollection.new(
          {
            value: @editable_fields
          }
        )
    end
  end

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

  def thank_you
    @editables =
      EditableFieldsCollection.new(
        {
          value: @editable_fields
        }
      )
    empty_cart
  end

  private

  def get_editable_fields
    @editable_fields = Page.find_by(name: params[:action]).editable_fields
  end
end
