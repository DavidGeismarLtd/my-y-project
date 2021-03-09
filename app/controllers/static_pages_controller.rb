# frozen_string_literal: true

class StaticPagesController < ApplicationController
  STANDARD_EDITABLE_PAGES = %i[
    house_rules
    pedagogical_method
    financing
    legal_notice
    confidentiality
    terms
  ].freeze

  skip_before_action :authenticate_user!, except: %i[thank_you]
  before_action :set_editable_fields, only: STANDARD_EDITABLE_PAGES + %i[our_mission home thank_you scientific_expertise]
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

  def scientific_expertise
    @scientific_committee = Author.az_sorted.includes([{ avatar_attachment: :blob }])
    @editables =
      EditableFieldsCollection.new(
        {
          value: @editable_fields
        }
      )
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
    @featured_programs = Program.featured.includes([{ image_cover_attachment: :blob }, :category, { author: { avatar_attachment: :blob } }])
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

  def set_editable_fields
    @editable_fields = text_editable_fields + image_editable_fields
  end

  def text_editable_fields
    Page.find_by(name: params[:action])
        .editable_fields
        .where.not(kind: %w[background_image image])
  end

  def image_editable_fields
    Page.find_by(name: params[:action])
        .editable_fields
        .where(kind: %w[background_image image])
        .includes([{ image_attachment: :blob }])
  end
end
